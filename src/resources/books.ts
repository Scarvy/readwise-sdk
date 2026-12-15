import { ReadwiseError } from "../errors.ts";
import type { HttpClient, RequestOptions } from "../http.ts";
import { paginateByNextUrl, type PagedList } from "../pagination.ts";
import type { QueryOf, Schemas } from "../types.ts";

/**
 * Read and change your Readwise Books library. Available as `readwise.books`.
 *
 * The Books API is experimental, so Readwise can change it without notice.
 *
 * Methods that take several items return one result for each item. Some items can
 * fail while others succeed, so check `status` on each result.
 */
export class Books {
  readonly #http: HttpClient;
  /** Your lists of books. */
  readonly lists: BookLists;
  /** EPUB uploads. */
  readonly uploads: BookUploads;
  /** Your reading sessions. */
  readonly sessions: ReadingSessions;
  /** Your reading totals. */
  readonly stats: ReadingStats;
  /** Tokens that let a website show your books. */
  readonly publicTokens: PublicTokens;

  constructor(http: HttpClient) {
    this.#http = http;
    this.lists = new BookLists(http);
    this.uploads = new BookUploads(http);
    this.sessions = new ReadingSessions(http);
    this.stats = new ReadingStats(http);
    this.publicTokens = new PublicTokens(http);
  }

  /**
   * Lists the books in your library, with optional filters.
   *
   * This includes deleted books unless you filter by `status`.
   */
  list(
    query: QueryOf<"booksListBooks"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["Book"]> {
    return paginateByNextUrl(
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

  /**
   * Adds up to 10 books to your library.
   *
   * If you already have a book, Readwise updates it and returns the status
   * `existing`.
   *
   * @example
   * ```ts
   * await readwise.books.create([
   *   { product: { isbn: "9780141439549" }, status: "want_to_read" },
   * ]);
   * ```
   */
  async create(items: Schemas["CreateBookItem"][], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "post",
      "/books/api/v1/books",
      { body: { items } },
      options,
    );
    return results;
  }

  /**
   * Updates up to 100 books. Fields that you leave out stay the same. Pass `null` to
   * clear a date, rating or review.
   */
  async update(items: Schemas["UpdateBookItem"][], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "patch",
      "/books/api/v1/books",
      { body: { items } },
      options,
    );
    return results;
  }

  /**
   * Moves up to 100 books to the deleted shelf.
   *
   * To restore a book, give it another `status` with {@link Books.update}.
   */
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

/** Organize your books into lists. Available as `readwise.books.lists`. */
export class BookLists {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /** Gets all your lists, with the most recently changed first. */
  async list(options?: RequestOptions) {
    const { results } = await this.#http.request(
      "get",
      "/books/api/v1/lists",
      {},
      options,
    );
    return results;
  }

  /** Creates an empty list. */
  create(body: Schemas["CreateListRequest"], options?: RequestOptions) {
    return this.#http.request("post", "/books/api/v1/lists", { body }, options);
  }

  /** Changes the name or description of a list. */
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

  /**
   * Deletes a list. The books stay in your library.
   *
   * @returns The deleted list.
   */
  delete(id: string, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      "/books/api/v1/lists/{id}",
      { path: { id } },
      options,
    );
  }

  /** Adds up to 100 books to a list. */
  async addBooks(id: string, ids: number[], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "post",
      "/books/api/v1/lists/{id}/books",
      { path: { id }, body: { ids } },
      options,
    );
    return results;
  }

  /** Removes up to 100 books from a list. The books stay in your library. */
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

/** An EPUB file to upload. */
export interface UploadInput {
  /** The contents of the file. */
  file: Blob;
  /** The file name. It must end in `.epub`. */
  file_name: string;
  /** The shelf for the new book. Defaults to `want_to_read`. */
  status?: Schemas["CompleteUploadItem"]["status"];
}

/** Upload EPUB files to your library. Available as `readwise.books.uploads`. */
export class BookUploads {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /**
   * Uploads an EPUB file and adds it to your library.
   *
   * Readwise processes the file after this method returns. The book is available
   * when {@link BookUploads.list} shows the upload as `ready`.
   *
   * @example
   * ```ts
   * import { openAsBlob } from "node:fs";
   *
   * const upload = await readwise.books.uploads.upload({
   *   file: await openAsBlob("middlemarch.epub"),
   *   file_name: "middlemarch.epub",
   * });
   * ```
   *
   * @throws {@link ReadwiseError} if Readwise rejects the file.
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

  /**
   * Starts up to 10 uploads and returns a URL for each file.
   *
   * Send each file to its `upload_url`, then call {@link BookUploads.complete}. To do
   * all of this in one step, use {@link BookUploads.upload}.
   */
  async create(items: Schemas["CreateUploadItem"][], options?: RequestOptions) {
    const { results } = await this.#http.request(
      "post",
      "/books/api/v1/uploads",
      { body: { items } },
      options,
    );
    return results;
  }

  /** Adds up to 10 uploaded files to your library. */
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

  /** Lists your uploads, with optional filters. */
  list(
    query: QueryOf<"booksListUploads"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["Upload"]> {
    return paginateByNextUrl(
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

/** Read and record reading sessions. Available as `readwise.books.sessions`. */
export class ReadingSessions {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /** Lists your reading sessions, with optional filters. */
  list(
    query: QueryOf<"booksListSessions"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["Session"]> {
    return paginateByNextUrl(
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
   * Records up to 10 finished reading sessions.
   *
   * Each `format` needs its own start and end positions: `percent_at_start` and
   * `percent_at_end` for an ebook, `page_at_start` and `page_at_end` for a paper book,
   * or `seconds_at_start` and `seconds_at_end` for an audiobook.
   *
   * Readwise does not check for duplicates. If you send a session twice, it is
   * recorded twice.
   *
   * @example
   * ```ts
   * await readwise.books.sessions.create([
   *   {
   *     book_id: 4790033,
   *     started_at: "2026-09-10T20:14:05Z",
   *     ended_at: "2026-09-10T20:58:35Z",
   *     format: "paper",
   *     page_at_start: 120,
   *     page_at_end: 148,
   *   },
   * ]);
   * ```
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

  /**
   * Changes the captions of up to 100 sessions. A session must be in your feed to have
   * a caption.
   */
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

  /** Deletes up to 100 sessions and removes the XP they earned. */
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

/** Read your reading totals. Available as `readwise.books.stats`. */
export class ReadingStats {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /**
   * Gets your reading totals for each day in a date range.
   *
   * The range can cover up to 366 days after `from`, and it includes both dates.
   *
   * @example
   * ```ts
   * const days = await readwise.books.stats.byDay({
   *   from: "2026-01-01",
   *   to: "2026-12-31",
   * });
   * ```
   */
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

  /**
   * Gets your reading totals for a year.
   *
   * @param year - Leave this out to get the totals for all time.
   */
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

/**
 * Manage the tokens that let a website show your books. Available as
 * `readwise.books.publicTokens`.
 *
 * Use a token with {@link ReadwisePublicFeed}.
 */
export class PublicTokens {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /**
   * Creates a public token.
   *
   * This publishes your books and reading totals. Save the `token` value, because
   * Readwise only returns it once.
   */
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

  /** Lists your public tokens, without their values. */
  list(
    query: QueryOf<"booksListPublicTokens"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["PublicToken"]> {
    return paginateByNextUrl(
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

  /**
   * Revokes a public token. Your data stays public until you revoke every token.
   *
   * @returns The revoked token.
   */
  revoke(id: number, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      "/books/api/v1/public-tokens/{id}",
      { path: { id } },
      options,
    );
  }
}
