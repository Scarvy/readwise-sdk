import { ReadwiseError } from "../errors.ts";
import type { Http, RequestOptions } from "../http.ts";
import { byNextUrl, type PagedList } from "../pagination.ts";
import type { QueryOf, Schemas } from "../types.ts";

/**
 * The Readwise Books library (Books API v1). Readwise calls this API
 * experimental: it can change without notice.
 *
 * Batch methods return one result per item. An item can fail while the request
 * succeeds, so check `status` on every result.
 */
export class Books {
  readonly #http: Http;
  readonly lists: BookLists;
  readonly uploads: BookUploads;
  readonly sessions: ReadingSessions;
  readonly stats: ReadingStats;
  readonly publicTokens: PublicTokens;

  constructor(http: Http) {
    this.#http = http;
    this.lists = new BookLists(http);
    this.uploads = new BookUploads(http);
    this.sessions = new ReadingSessions(http);
    this.stats = new ReadingStats(http);
    this.publicTokens = new PublicTokens(http);
  }

  /** Lists books on every shelf, including deleted, unless you set `status`. */
  list(
    query: QueryOf<"booksListBooks"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["Book"]> {
    return byNextUrl(
      (cursor) =>
        this.#http.request(
          "get",
          "/books/api/v1/books",
          { query: { ...query, cursor } },
          options,
        ),
      query.cursor,
    );
  }

  /** Adds 1 to 10 books. A book you already have is updated instead. */
  async create(items: Schemas["CreateBookItem"][], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "post",
      "/books/api/v1/books",
      { body: { items } },
      options,
    );
    return results;
  }

  /** Updates 1 to 100 books. */
  async update(items: Schemas["UpdateBookItem"][], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "patch",
      "/books/api/v1/books",
      { body: { items } },
      options,
    );
    return results;
  }

  /** Moves 1 to 100 books to the deleted shelf. Undo it with `update`. */
  async delete(ids: number[], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "delete",
      "/books/api/v1/books",
      { query: { ids } },
      options,
    );
    return results;
  }
}

export class BookLists {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  /** Returns every list. This endpoint is not paginated. */
  async list(options?: RequestOptions) {
    const { results } = await this.#http.request(
      "get",
      "/books/api/v1/lists",
      {},
      options,
    );
    return results;
  }

  create(body: Schemas["CreateListRequest"], options?: RequestOptions) {
    return this.#http.request("post", "/books/api/v1/lists", { body }, options);
  }

  update(
    id: string,
    body: Schemas["UpdateListRequest"],
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      "/books/api/v1/lists/{id}",
      { path: { id }, body },
      options,
    );
  }

  /** Deletes a list and returns it. Its books stay in the library. */
  delete(id: string, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      "/books/api/v1/lists/{id}",
      { path: { id } },
      options,
    );
  }

  /** Adds 1 to 100 books to a list. */
  async addBooks(id: string, ids: number[], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "post",
      "/books/api/v1/lists/{id}/books",
      { path: { id }, body: { ids } },
      options,
    );
    return results;
  }

  /** Takes 1 to 100 books off a list. */
  async removeBooks(id: string, ids: number[], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "delete",
      "/books/api/v1/lists/{id}/books",
      { path: { id }, query: { ids } },
      options,
    );
    return results;
  }
}

export interface UploadInput {
  /** The EPUB file. */
  file: Blob;
  /** Must end in `.epub`. */
  file_name: string;
  /** Shelf for the new book. Defaults to `want_to_read`. */
  status?: Schemas["CompleteUploadItem"]["status"];
}

export class BookUploads {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  /**
   * Uploads one EPUB: starts the upload, sends the file and completes it.
   * Readwise then processes the file, so poll `list({ ids: [upload.id] })`
   * until `upload_status` is `ready` to get the book.
   */
  async upload(
    { file, file_name, status }: UploadInput,
    options?: RequestOptions,
  ): Promise<Schemas["Upload"]> {
    const [started] = await this.create(
      [{ file_name, size: file.size }],
      options,
    );
    if (!started?.upload || !started.upload_url)
      throw new ReadwiseError(
        `Could not start the upload: ${started?.error?.message ?? "no result"}`,
      );
    const response = await fetch(started.upload_url, {
      method: "PUT",
      headers: started.upload_headers ?? {},
      body: file,
      signal: options?.signal,
    });
    if (!response.ok)
      throw new ReadwiseError(`The file upload failed: ${response.status}`);
    const [completed] = await this.complete(
      [{ id: started.upload.id, status }],
      options,
    );
    if (!completed?.upload)
      throw new ReadwiseError(
        `Could not complete the upload: ${completed?.error?.message ?? "no result"}`,
      );
    return completed.upload;
  }

  /** Starts 1 to 10 uploads. Most callers want `upload` instead. */
  async create(items: Schemas["CreateUploadItem"][], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "post",
      "/books/api/v1/uploads",
      { body: { items } },
      options,
    );
    return results;
  }

  /** Completes 1 to 10 uploads whose files have been sent. */
  async complete(
    items: Schemas["CompleteUploadItem"][],
    options?: RequestOptions,
  ) {
    const { results } = await this.#http.request(
      "post",
      "/books/api/v1/uploads/complete",
      { body: { items } },
      options,
    );
    return results;
  }

  list(
    query: QueryOf<"booksListUploads"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["Upload"]> {
    return byNextUrl(
      (cursor) =>
        this.#http.request(
          "get",
          "/books/api/v1/uploads",
          { query: { ...query, cursor } },
          options,
        ),
      query.cursor,
    );
  }
}

export class ReadingSessions {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  list(
    query: QueryOf<"booksListSessions"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["Session"]> {
    return byNextUrl(
      (cursor) =>
        this.#http.request(
          "get",
          "/books/api/v1/sessions",
          { query: { ...query, cursor } },
          options,
        ),
      query.cursor,
    );
  }

  /**
   * Records 1 to 10 finished sessions. Readwise does not detect duplicates, so
   * calling this twice records the sessions twice.
   */
  async create(
    items: Schemas["CreateSessionItem"][],
    options?: RequestOptions,
  ) {
    const { results } = await this.#http.request(
      "post",
      "/books/api/v1/sessions",
      { body: { items } },
      options,
    );
    return results;
  }

  /** Changes the caption of 1 to 100 sessions that are in your feed. */
  async update(
    items: Schemas["UpdateSessionItem"][],
    options?: RequestOptions,
  ) {
    const { results } = await this.#http.request(
      "patch",
      "/books/api/v1/sessions",
      { body: { items } },
      options,
    );
    return results;
  }

  /** Deletes 1 to 100 sessions. */
  async delete(ids: number[], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "delete",
      "/books/api/v1/sessions",
      { query: { ids } },
      options,
    );
    return results;
  }
}

export class ReadingStats {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  /** Returns one entry per day. Dates are `YYYY-MM-DD`, at most 366 days apart. */
  async byDay(
    query: QueryOf<"booksGetSessionsByDay">,
    options?: RequestOptions,
  ) {
    const { results } = await this.#http.request(
      "get",
      "/books/api/v1/stats/sessions-by-day",
      { query },
      options,
    );
    return results;
  }

  /** Returns totals for one year, or for all time without a year. */
  summary(year?: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      "/books/api/v1/stats/summary",
      {
        query:
          year === undefined
            ? { period: "all_time" }
            : { period: "year", year },
      },
      options,
    );
  }
}

/** Tokens for the public feed. Creating one publishes your books and totals. */
export class PublicTokens {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  /** Creates a token and publishes your data. Its value is shown only once. */
  create(
    body: Schemas["CreatePublicTokenRequest"] = {},
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "post",
      "/books/api/v1/public-tokens",
      { body },
      options,
    );
  }

  list(
    query: QueryOf<"booksListPublicTokens"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["PublicToken"]> {
    return byNextUrl(
      (cursor) =>
        this.#http.request(
          "get",
          "/books/api/v1/public-tokens",
          { query: { ...query, cursor } },
          options,
        ),
      query.cursor,
    );
  }

  revoke(id: number, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      "/books/api/v1/public-tokens/{id}",
      { path: { id } },
      options,
    );
  }
}
