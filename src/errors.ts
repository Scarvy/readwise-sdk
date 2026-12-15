import type { components } from "./generated/schema.ts";

type BooksError = components["schemas"]["BooksError"];

/** Base class of every error this SDK throws itself. */
export class ReadwiseError extends Error {
  override name = "ReadwiseError";
}

/** The request never got a response: a network failure or a timeout. See `cause`. */
export class ReadwiseConnectionError extends ReadwiseError {
  override name = "ReadwiseConnectionError";
}

/** Readwise answered with an error status. */
export class ReadwiseAPIError extends ReadwiseError {
  override name = "ReadwiseAPIError";
  readonly status: number;
  /** The parsed JSON body, or the raw text when it was not JSON. */
  readonly body: unknown;
  /** Error code. Books API only. */
  readonly code?: BooksError["code"];
  /** One entry per problem field. Books API only. */
  readonly details?: BooksError["details"];

  constructor(status: number, body: unknown) {
    const { error, detail } = (
      typeof body === "object" && body !== null ? body : {}
    ) as { error?: Partial<BooksError>; detail?: unknown };
    const reason =
      error?.message ?? (typeof detail === "string" ? detail : undefined);
    super(`Readwise returned ${status}${reason ? `: ${reason}` : ""}`);
    this.status = status;
    this.body = body;
    this.code = error?.code;
    this.details = error?.details;
  }
}

/** Still rate limited after the allowed retries, or asked to wait too long. */
export class ReadwiseRateLimitError extends ReadwiseAPIError {
  override name = "ReadwiseRateLimitError";
  /** Seconds Readwise asked to wait, when it said so. */
  readonly retryAfter?: number;

  constructor(status: number, body: unknown, retryAfter?: number) {
    super(status, body);
    this.retryAfter = retryAfter;
  }
}
