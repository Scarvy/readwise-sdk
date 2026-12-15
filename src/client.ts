import { ReadwiseAPIError, ReadwiseError } from "./errors.ts";
import { HttpClient, type HttpOptions, type RequestOptions } from "./http.ts";
import { paginateByNextUrl, type PagedList } from "./pagination.ts";
import { Books } from "./resources/books.ts";
import { DailyReview } from "./resources/daily-review.ts";
import { Highlights } from "./resources/highlights.ts";
import { Reader } from "./resources/reader.ts";
import type { QueryOf, Schemas } from "./types.ts";

/** Options for {@link Readwise}. */
export interface ReadwiseOptions extends HttpOptions {
  /**
   * Your access token from https://readwise.io/access_token. Defaults to the
   * `READWISE_TOKEN` environment variable.
   */
  token?: string;
  /**
   * An OAuth access token, used instead of `token`. Readwise documents OAuth for the
   * Books API only.
   */
  oauthToken?: string;
}

/**
 * A client for the Readwise, Reader and Readwise Books APIs.
 *
 * @example
 * ```ts
 * import { Readwise } from "readwise-sdk";
 *
 * const readwise = new Readwise({ token: "YOUR_TOKEN" });
 * const review = await readwise.dailyReview.get();
 * ```
 */
export class Readwise {
  readonly #http: HttpClient;
  /** Your Readwise highlights. */
  readonly highlights: Highlights;
  /** Your daily review. */
  readonly dailyReview: DailyReview;
  /** Your documents in Reader. */
  readonly reader: Reader;
  /** Your Readwise Books library (experimental). */
  readonly books: Books;

  /** @throws {@link ReadwiseError} if there is no token. */
  constructor(options: ReadwiseOptions = {}) {
    // `process` does not exist in browsers.
    const token = options.token ?? globalThis.process?.env?.READWISE_TOKEN;
    if (!token && !options.oauthToken)
      throw new ReadwiseError(
        "No Readwise token. Pass `token` or set READWISE_TOKEN. Get one at https://readwise.io/access_token",
      );
    this.#http = new HttpClient(
      {
        Authorization: options.oauthToken
          ? `Bearer ${options.oauthToken}`
          : `Token ${token}`,
      },
      options,
    );
    this.highlights = new Highlights(this.#http);
    this.dailyReview = new DailyReview(this.#http);
    this.reader = new Reader(this.#http);
    this.books = new Books(this.#http);
  }

  /** Checks whether your token is valid. */
  async checkAuth(options?: RequestOptions): Promise<boolean> {
    try {
      await this.#http.request("get", "/api/v2/auth/", {}, options);
      return true;
    } catch (error) {
      if (error instanceof ReadwiseAPIError && error.status === 401)
        return false;
      throw error;
    }
  }
}

/** Options for {@link ReadwisePublicFeed}. */
export interface PublicFeedOptions extends HttpOptions {
  /** A public token. You can safely include it in a web page. */
  publicToken: string;
  /** The `profile_id` that Readwise returned with the token. */
  profileId: number;
}

/**
 * A client for the books and reading totals that someone has published.
 *
 * It needs a public token instead of an access token, so you can use it in a web
 * page. Create a token with {@link PublicTokens.create}.
 *
 * @example
 * ```ts
 * import { ReadwisePublicFeed } from "readwise-sdk";
 *
 * const feed = new ReadwisePublicFeed({
 *   publicToken: "YOUR_PUBLIC_TOKEN",
 *   profileId: 123,
 * });
 * const finished = await feed.books({ status: "finished" }).firstPage();
 * ```
 */
export class ReadwisePublicFeed {
  readonly #http: HttpClient;
  readonly #path: { profile_id: number };

  constructor(options: PublicFeedOptions) {
    this.#http = new HttpClient(
      { "Books-Public-Token": options.publicToken },
      options,
    );
    this.#path = { profile_id: options.profileId };
  }

  /** Lists the published books, with optional filters. */
  books(
    query: QueryOf<"booksListPublicBooks"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["PublicBook"]> {
    return paginateByNextUrl(
      (cursor) =>
        this.#http.request(
          "get",
          "/books/api/v1/public/{profile_id}/books",
          { path: this.#path, query: { ...query, cursor } },
          options,
        ),
      query.cursor,
    );
  }

  /**
   * Gets the published reading totals for a year.
   *
   * @param year - Leave this out to get the totals for all time.
   */
  stats(year?: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      "/books/api/v1/public/{profile_id}/stats",
      { path: this.#path, query: { year } },
      options,
    );
  }
}
