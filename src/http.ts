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
type Body<O> = O extends {
  requestBody: { content: { "application/json": infer T } };
}
  ? T
  : never;
type Query<O> = O extends { parameters: { query?: infer T } } ? T : never;
type Result<O> = O extends { responses: infer R }
  ? {
      [S in keyof R & SuccessStatus]: R[S] extends {
        content: { "application/json": infer T };
      }
        ? T
        : void;
    }[keyof R & SuccessStatus]
  : never;

type Input<O> = { query?: Query<O> } & ([PathParams<O>] extends [never]
  ? { path?: undefined }
  : { path: PathParams<O> }) &
  ([Body<O>] extends [never] ? { body?: undefined } : { body: Body<O> });

export interface RequestOptions {
  /** Cancels the request, including any wait before a retry. */
  signal?: AbortSignal;
}

export interface HttpOptions {
  /** Defaults to `https://readwise.io`. */
  baseUrl?: string;
  /** Retries after the first attempt. Defaults to 3. */
  maxRetries?: number;
  /** Longest `Retry-After` to wait for before throwing. Defaults to 90 seconds. */
  maxRetryAfterSeconds?: number;
  /** Time limit of each attempt. Defaults to 60 seconds. */
  timeoutMs?: number;
  /** Custom `fetch`, for proxies or tests. */
  fetch?: typeof fetch;
}

/** The only array parameter sent as `tag=a&tag=b`. The others are `ids=1,2`. */
const REPEATED_PARAMS = new Set(["tag"]);

export class Http {
  readonly #headers: Record<string, string>;
  readonly #baseUrl: string;
  readonly #maxRetries: number;
  readonly #maxRetryAfter: number;
  readonly #timeoutMs: number;
  readonly #fetch: typeof fetch;

  constructor(headers: Record<string, string>, options: HttpOptions) {
    this.#headers = headers;
    this.#baseUrl = (options.baseUrl ?? "https://readwise.io").replace(
      /\/+$/,
      "",
    );
    this.#maxRetries = options.maxRetries ?? 3;
    this.#maxRetryAfter = options.maxRetryAfterSeconds ?? 90;
    this.#timeoutMs = options.timeoutMs ?? 60_000;
    this.#fetch = options.fetch ?? ((...args) => globalThis.fetch(...args));
  }

  /** Sends a request that the spec defines and returns the response body. */
  async request<P extends keyof paths, M extends MethodOf<P>>(
    method: M,
    path: P,
    input: Input<paths[P][M]>,
    options?: RequestOptions,
  ): Promise<Result<paths[P][M]>> {
    return (await this.requestWithStatus(method, path, input, options)).data;
  }

  async requestWithStatus<P extends keyof paths, M extends MethodOf<P>>(
    method: M,
    path: P,
    input: Input<paths[P][M]>,
    options: RequestOptions = {},
  ): Promise<{ status: number; data: Result<paths[P][M]> }> {
    const url =
      this.#baseUrl +
      fillPath(path, input.path) +
      toQueryString(input.query as Record<string, unknown> | undefined);
    const init: RequestInit = {
      method: method.toUpperCase(),
      headers: { ...this.#headers },
    };
    if (input.body !== undefined) {
      init.body = JSON.stringify(input.body);
      init.headers = { ...this.#headers, "Content-Type": "application/json" };
    }
    const { status, body } = await this.#send(url, init, options.signal);
    return { status, data: body as Result<paths[P][M]> };
  }

  /** Uploads a file to a pre-signed URL. Never sends the Readwise credential. */
  async put(
    url: string,
    file: Blob,
    headers: Record<string, string>,
    options: RequestOptions = {},
  ): Promise<void> {
    let response: Response;
    try {
      response = await this.#fetch(url, {
        method: "PUT",
        body: file,
        headers,
        signal: options.signal,
      });
    } catch (cause) {
      options.signal?.throwIfAborted();
      throw new ReadwiseConnectionError("The file upload failed", { cause });
    }
    if (!response.ok)
      throw new ReadwiseAPIError(response.status, await readBody(response));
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
        response = await this.#fetch(url, {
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
        const retryAfter = parseRetryAfter(response.headers.get("Retry-After"));
        if (canRetry && (retryAfter ?? 0) <= this.#maxRetryAfter) {
          await sleep(
            retryAfter === undefined ? backoff(attempt) : retryAfter * 1000,
            signal,
          );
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
    const value = values[name];
    // An empty id would turn `/update/{id}/` into a different endpoint.
    if (value === undefined || value === null || value === "")
      throw new TypeError(`${name} is required`);
    return encodeURIComponent(value);
  });
}

function toQueryString(query: Record<string, unknown> = {}): string {
  const search = new URLSearchParams();
  for (const [name, value] of Object.entries(query)) {
    if (value === undefined || value === null) continue;
    if (Array.isArray(value) && REPEATED_PARAMS.has(name))
      for (const item of value) search.append(name, String(item));
    else search.append(name, String(value)); // Arrays join with commas.
  }
  const text = search.toString();
  return text && `?${text}`;
}

async function readBody(response: Response): Promise<unknown> {
  const text = await response.text();
  if (!text) return undefined;
  try {
    return JSON.parse(text);
  } catch (cause) {
    if (response.ok) throw cause;
    return text;
  }
}

function parseRetryAfter(value: string | null): number | undefined {
  if (!value) return undefined;
  const seconds = Number(value);
  if (Number.isFinite(seconds)) return Math.max(0, seconds);
  const date = Date.parse(value);
  return Number.isNaN(date)
    ? undefined
    : Math.max(0, (date - Date.now()) / 1000);
}

const backoff = (attempt: number) =>
  500 * 2 ** attempt * (0.75 + Math.random() / 2);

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
    if (signal?.aborted) abort();
    else signal?.addEventListener("abort", abort, { once: true });
  });
}
