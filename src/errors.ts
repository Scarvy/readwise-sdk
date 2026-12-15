import type { components } from "./generated/schema.ts";

type BooksError = components["schemas"]["BooksError"];

/** The base class for errors from this SDK. */
export class ReadwiseError extends Error {
  override name = "ReadwiseError";
}

/**
 * Thrown when the SDK gets no response, because of a network problem or a timeout.
 * The original error is in `cause`.
 */
export class ReadwiseConnectionError extends ReadwiseError {
  override name = "ReadwiseConnectionError";
}

/**
 * Thrown when Readwise returns an error.
 *
 * @example
 * ```ts
 * try {
 *   await readwise.highlights.dailyReview.get();
 * } catch (error) {
 *   if (error instanceof ReadwiseAPIError && error.status === 404) {
 *     console.log("There is no review today.");
 *   } else {
 *     throw error;
 *   }
 * }
 * ```
 */
export class ReadwiseAPIError extends ReadwiseError {
  override name = "ReadwiseAPIError";
  /** The HTTP status code. */
  readonly status: number;
  /** The response body, as parsed JSON or as text. */
  readonly body: unknown;
  /** The type of error. Only the Books API sets this. */
  readonly code?: BooksError["code"];
  /** The fields that caused the error. Only the Books API sets this. */
  readonly details?: BooksError["details"];

  constructor(status: number, body: unknown) {
    const { error, detail } = (body ?? {}) as {
      error?: BooksError;
      detail?: string;
    };
    // Validation errors from Highlights and Reader have a message for each field.
    const reason =
      error?.message ??
      detail ??
      (typeof body === "object" ? JSON.stringify(body) : undefined);
    super(`Readwise returned ${status}${reason ? `: ${reason}` : ""}`);
    this.status = status;
    this.body = body;
    this.code = error?.code;
    this.details = error?.details;
  }
}

/**
 * Thrown when a request is still rate limited after the SDK has retried it, or when
 * the wait is longer than `maxRetryAfterSeconds`.
 */
export class ReadwiseRateLimitError extends ReadwiseAPIError {
  override name = "ReadwiseRateLimitError";
  /** How many seconds to wait before you try again. */
  readonly retryAfter: number;

  constructor(status: number, body: unknown, retryAfter: number) {
    super(status, body);
    this.retryAfter = retryAfter;
  }
}
