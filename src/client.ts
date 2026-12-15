import { ReadwiseAPIError, ReadwiseError } from "./errors.ts";
import { Http, type HttpOptions, type RequestOptions } from "./http.ts";
import { byNextUrl, type PagedList } from "./pagination.ts";
import { Books } from "./resources/books.ts";
import { DailyReview } from "./resources/daily-review.ts";
import { Highlights } from "./resources/highlights.ts";
import { Reader } from "./resources/reader.ts";
import type { QueryOf, Schemas } from "./types.ts";

export interface ReadwiseOptions extends HttpOptions {
  /**
   * Access token from https://readwise.io/access_token. Defaults to the
   * `READWISE_TOKEN` environment variable.
   */
  token?: string;
  /** OAuth access token. Documented for the Books API only. */
  oauthToken?: string;
}

/** Client for the Readwise, Reader and Readwise Books APIs. */
export class Readwise {
  readonly #http: Http;
  readonly highlights: Highlights;
  readonly dailyReview: DailyReview;
  readonly reader: Reader;
  readonly books: Books;

  constructor(options: ReadwiseOptions = {}) {
    const token =
      options.token ?? (options.oauthToken ? undefined : envToken());
    if (!token && !options.oauthToken)
      throw new ReadwiseError(
        "No Readwise token. Pass `token` or set READWISE_TOKEN. Get one at https://readwise.io/access_token",
      );
    this.#http = new Http(
      {
        Authorization: token
          ? `Token ${token}`
          : `Bearer ${options.oauthToken}`,
      },
      options,
    );
    this.highlights = new Highlights(this.#http);
    this.dailyReview = new DailyReview(this.#http);
    this.reader = new Reader(this.#http);
    this.books = new Books(this.#http);
  }

  /** Returns whether Readwise accepts the token. */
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

export interface PublicFeedOptions extends HttpOptions {
  /** A public token. Unlike an access token, it is safe to use in a web page. */
  publicToken: string;
  /** The `profile_id` of the public token. */
  profileId: number;
}

/** Reads the books and totals an account has published (Books API v1). */
export class ReadwisePublicFeed {
  readonly #http: Http;
  readonly #path: { profile_id: number };

  constructor(options: PublicFeedOptions) {
    this.#http = new Http(
      { "Books-Public-Token": options.publicToken },
      options,
    );
    this.#path = { profile_id: options.profileId };
  }

  books(
    query: QueryOf<"booksListPublicBooks"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["PublicBook"]> {
    return byNextUrl(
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

  /** Returns totals for one year, or for all time without a year. */
  stats(year?: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      "/books/api/v1/public/{profile_id}/stats",
      { path: this.#path, query: { year } },
      options,
    );
  }
}

function envToken(): string | undefined {
  // `process` does not exist in browsers and some edge runtimes.
  const { process } = globalThis as {
    process?: { env?: Record<string, string | undefined> };
  };
  return process?.env?.READWISE_TOKEN;
}
