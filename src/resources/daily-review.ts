import type { HttpClient, RequestOptions } from "../http.ts";

/** Read and complete the daily review. Available as `readwise.highlights.dailyReview`. */
export class DailyReview {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /**
   * Gets the latest daily review.
   *
   * @throws {@link ReadwiseAPIError} with status 404 if there is no review.
   */
  get(options?: RequestOptions) {
    return this.#http.request("get", "/api/v2/review/", {}, options);
  }

  /** Marks the daily review as complete. */
  complete(options?: RequestOptions) {
    return this.#http.request("post", "/api/v2/review/complete/", {}, options);
  }
}
