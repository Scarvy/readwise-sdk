import {
  ReadwiseAPIError,
  ReadwiseConnectionError,
  ReadwiseRateLimitError,
} from "./errors.ts";
import type { paths } from "./generated/schema.ts";

type Method = "get" | "post" | "patch" | "delete";
type SuccessStatus = 200 | 201 | 204 | 207;

/** Methods the spec defines for a path. */
type MethodOf<P extends keyof paths> = {
  [M in Method]: paths[P][M] extends { responses: unknown } ? M : never;
}[Method];

type PathParams<O> = O extends { parameters: { path: infer T } } ? T : never;
type RequestBody<O> = O extends {
  requestBody: { content: { "application/json": infer T } };
}
  ? T
  : never;
type Query<O> = O extends { parameters: { query?: infer T } } ? T : never;
type ResponseBody<O> = O extends { responses: infer R }
  ? {
      [S in keyof R & SuccessStatus]: R[S] extends {
        content: { "application/json": infer T };
      }
        ? T
        : void;
    }[keyof R & SuccessStatus]
  : never;

type RequestInput<O> = { query?: Query<O> } & ([PathParams<O>] extends [never]
  ? { path?: undefined }
  : { path: PathParams<O> }) &
  ([RequestBody<O>] extends [never]
    ? { body?: undefined }
    : { body: RequestBody<O> });

/** Options for a single request. */
export interface RequestOptions {
  /** Cancels the request, including any retries. */
  signal?: AbortSignal;
}

/** Options for every request that a client makes. */
export interface HttpOptions {
  /** The address of the API. Defaults to `https://readwise.io`. */
  baseUrl?: string;
  /** How many times to retry a failed request. Defaults to 3. */
  maxRetries?: number;
  /**
   * The longest time to wait when Readwise limits the request rate, in seconds.
   * Defaults to 90.
   */
  maxRetryAfterSeconds?: number;
  /** How long to wait for a response, in milliseconds. Defaults to 60,000. */
  timeoutMs?: number;
}

/** Sends requests and retries them when it is safe to do so. */
export class HttpClient {
  readonly #headers: Record<string, string>;
  readonly #baseUrl: string;
  readonly #maxRetries: number;
  readonly #maxRetryAfter: number;
  readonly #timeoutMs: number;

  constructor(headers: Record<string, string>, options: HttpOptions) {
    this.#headers = headers;
    this.#baseUrl = options.baseUrl ?? "https://readwise.io";
    this.#maxRetries = options.maxRetries ?? 3;
    this.#maxRetryAfter = options.maxRetryAfterSeconds ?? 90;
    this.#timeoutMs = options.timeoutMs ?? 60_000;
  }

  /** Sends a request and returns the response body. The types come from the spec. */
  async request<P extends keyof paths, M extends MethodOf<P>>(
    method: M,
    path: P,
    input: RequestInput<paths[P][M]>,
    options?: RequestOptions,
  ): Promise<ResponseBody<paths[P][M]>> {
    return (await this.requestWithStatus(method, path, input, options)).data;
  }

  /** Like `request`, but also returns the HTTP status. */
  async requestWithStatus<P extends keyof paths, M extends MethodOf<P>>(
    method: M,
    path: P,
    input: RequestInput<paths[P][M]>,
    options: RequestOptions = {},
  ): Promise<{ status: number; data: ResponseBody<paths[P][M]> }> {
    const url =
      this.#baseUrl +
      fillPath(path, input.path) +
      toQueryString(input.query as Record<string, unknown> | undefined);
    const init: RequestInit = {
      method: method.toUpperCase(),
      headers:
        input.body === undefined
          ? this.#headers
          : { ...this.#headers, "Content-Type": "application/json" },
      body: JSON.stringify(input.body),
    };
    const { status, body } = await this.#send(url, init, options.signal);
    return { status, data: body as ResponseBody<paths[P][M]> };
  }

  async #send(url: string, init: RequestInit, signal?: AbortSignal) {
    // A 429 was never processed, so any method can be sent again. After other
    // failures a write may have gone through, so only reads are repeated.
    const isRead = init.method === "GET";

    for (let attempt = 0; ; attempt++) {
      signal?.throwIfAborted();
      const canRetry = attempt < this.#maxRetries;
      const timeout = AbortSignal.timeout(this.#timeoutMs);
      let response: Response;
      let body: unknown;
      try {
        response = await fetch(url, {
          ...init,
          signal: signal ? AbortSignal.any([signal, timeout]) : timeout,
        });
        body = await readBody(response);
      } catch (cause) {
        signal?.throwIfAborted();
        if (isRead && canRetry) {
          await sleep(backoff(attempt), signal);
          continue;
        }
        throw new ReadwiseConnectionError(
          timeout.aborted
            ? `No response within ${this.#timeoutMs} ms`
            : "Could not reach Readwise",
          { cause },
        );
      }

      const { status } = response;
      if (response.ok) return { status, body };

      if (status === 429) {
        const retryAfter = Number(response.headers.get("Retry-After") ?? 1);
        if (canRetry && retryAfter <= this.#maxRetryAfter) {
          await sleep(retryAfter * 1000, signal);
          continue;
        }
        throw new ReadwiseRateLimitError(status, body, retryAfter);
      }
      if (status >= 500 && isRead && canRetry) {
        await sleep(backoff(attempt), signal);
        continue;
      }
      throw new ReadwiseAPIError(status, body);
    }
  }
}

function fillPath(path: string, params: unknown): string {
  const values = (params ?? {}) as Record<string, string | number>;
  return path.replace(/\{(\w+)\}/g, (_, name: string) => {
    const value = values[name]!;
    // An empty id would turn `/delete/{id}/` into a different URL.
    if (value === "") throw new TypeError(`${name} must not be empty`);
    return encodeURIComponent(value);
  });
}

function toQueryString(query: Record<string, unknown> = {}): string {
  const search = new URLSearchParams();
  for (const [name, value] of Object.entries(query)) {
    if (value === undefined) continue;
    // Reader takes `tag=a&tag=b`. Every other list is `ids=1,2`.
    if (name === "tag")
      for (const tag of value as string[]) search.append(name, tag);
    else search.append(name, String(value));
  }
  const text = search.toString();
  return text && `?${text}`;
}

async function readBody(response: Response): Promise<unknown> {
  const text = await response.text();
  if (!text) return undefined;
  try {
    return JSON.parse(text);
  } catch {
    return text; // Gateway errors can be HTML.
  }
}

const backoff = (attempt: number) => 500 * 2 ** attempt;

function sleep(ms: number, signal?: AbortSignal): Promise<void> {
  return new Promise((resolve, reject) => {
    const abort = () => {
      clearTimeout(timer);
      reject(signal?.reason);
    };
    const timer = setTimeout(() => {
      signal?.removeEventListener("abort", abort);
      resolve();
    }, ms);
    signal?.addEventListener("abort", abort, { once: true });
  });
}
