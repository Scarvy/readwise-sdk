import type { Http, RequestOptions } from "../http.ts";

/** The Readwise daily review (API v2). */
export class DailyReview {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  /** Returns the latest review. Throws a 404 `ReadwiseAPIError` without one. */
  get(options?: RequestOptions) {
    return this.#http.request("get", "/api/v2/review/", {}, options);
  }

  /** Marks the review complete. */
  complete(options?: RequestOptions) {
    return this.#http.request("post", "/api/v2/review/complete/", {}, options);
  }
}
