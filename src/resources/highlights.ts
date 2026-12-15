import type { HttpClient, RequestOptions } from "../http.ts";
import {
  paginateByCursor,
  paginateByNumber,
  type PagedList,
} from "../pagination.ts";
import type { QueryOf, Schemas } from "../types.ts";

const HIGHLIGHT = "/api/v2/highlights/{highlight_id}/";
const HIGHLIGHT_TAGS = "/api/v2/highlights/{highlight_id}/tags/";
const HIGHLIGHT_TAG = "/api/v2/highlights/{highlight_id}/tags/{tag_id}/";
const BOOK = "/api/v2/books/{book_id}/";
const BOOK_TAGS = "/api/v2/books/{book_id}/tags/";
const BOOK_TAG = "/api/v2/books/{book_id}/tags/{tag_id}/";

/** Create, read and change highlights. Available as `readwise.highlights`. */
export class Highlights {
  readonly #http: HttpClient;
  /** Tags on a highlight. */
  readonly tags: HighlightTags;
  /** The books, articles, tweets and podcasts that your highlights come from. */
  readonly library: HighlightLibrary;
  /** Your daily review. */
  readonly dailyReview: DailyReview;

  constructor(http: HttpClient) {
    this.#http = http;
    this.tags = new HighlightTags(http);
    this.library = new HighlightLibrary(http);
    this.dailyReview = new DailyReview(http);
  }

  /**
   * Creates one or more highlights.
   *
   * Readwise ignores a highlight with the same title, author, text and source URL
   * as an existing one.
   *
   * @returns The books that the highlights were added to.
   *
   * @example
   * ```ts
   * await readwise.highlights.create({
   *   text: "Call me Ishmael.",
   *   title: "Moby Dick",
   *   author: "Herman Melville",
   * });
   * ```
   */
  create(
    highlights: Schemas["CreateHighlight"] | Schemas["CreateHighlight"][],
    options?: RequestOptions,
  ): Promise<Schemas["CreatedHighlightBook"][]> {
    const body = { highlights: [highlights].flat() };
    return this.#http.request("post", "/api/v2/highlights/", { body }, options);
  }

  /**
   * Lists highlights, with optional filters.
   *
   * Readwise allows 20 of these requests per minute. To read a whole library, use
   * {@link Highlights.export} instead.
   */
  list(
    query: QueryOf<"highlightsListHighlights"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["Highlight"]> {
    return paginateByNumber(
      (page) =>
        this.#http.request(
          "get",
          "/api/v2/highlights/",
          { query: { ...query, page } },
          options,
        ),
      query.page,
    );
  }

  /**
   * Exports books together with their highlights.
   *
   * This is the best way to copy a whole library. To keep the copy up to date, pass
   * the time of your last export as `updatedAfter`.
   *
   * @example
   * ```ts
   * const books = await readwise.highlights
   *   .export({ updatedAfter: "2026-01-01T00:00:00Z" })
   *   .all();
   * ```
   */
  export(
    query: QueryOf<"highlightsExportHighlights"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["ExportedBook"]> {
    return paginateByCursor(
      (pageCursor: string | number | undefined) =>
        this.#http.request(
          "get",
          "/api/v2/export/",
          { query: { ...query, pageCursor } },
          options,
        ),
      query.pageCursor,
    );
  }

  /** Gets a highlight by its ID. */
  get(highlightId: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      HIGHLIGHT,
      { path: { highlight_id: highlightId } },
      options,
    );
  }

  /** Updates a highlight. Fields that you leave out stay the same. */
  update(
    highlightId: number,
    body: Schemas["UpdateHighlightRequest"],
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      HIGHLIGHT,
      { path: { highlight_id: highlightId }, body },
      options,
    );
  }

  /** Deletes a highlight. */
  delete(highlightId: number, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      HIGHLIGHT,
      { path: { highlight_id: highlightId } },
      options,
    );
  }
}

/** Read and change the tags on a highlight. Available as `readwise.highlights.tags`. */
export class HighlightTags {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /** Lists the tags on a highlight. */
  list(
    highlightId: number,
    query: QueryOf<"highlightsListHighlightTags"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["HighlightTag"]> {
    return paginateByNumber(
      (page) =>
        this.#http.request(
          "get",
          HIGHLIGHT_TAGS,
          { path: { highlight_id: highlightId }, query: { ...query, page } },
          options,
        ),
      query.page,
    );
  }

  /** Adds a tag to a highlight. */
  create(highlightId: number, name: string, options?: RequestOptions) {
    return this.#http.request(
      "post",
      HIGHLIGHT_TAGS,
      { path: { highlight_id: highlightId }, body: { name } },
      options,
    );
  }

  /** Gets one tag on a highlight. */
  get(highlightId: number, tagId: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      HIGHLIGHT_TAG,
      { path: { highlight_id: highlightId, tag_id: tagId } },
      options,
    );
  }

  /** Renames a tag on a highlight. */
  update(
    highlightId: number,
    tagId: number,
    name: string,
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      HIGHLIGHT_TAG,
      { path: { highlight_id: highlightId, tag_id: tagId }, body: { name } },
      options,
    );
  }

  /** Removes a tag from a highlight. */
  delete(highlightId: number, tagId: number, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      HIGHLIGHT_TAG,
      { path: { highlight_id: highlightId, tag_id: tagId } },
      options,
    );
  }
}

/**
 * Read and change your library: the books, articles, tweets and podcasts that your
 * highlights come from. Available as `readwise.highlights.library`.
 *
 * The API calls each of these a book, whatever its type. For the Books product, use
 * `readwise.books`.
 */
export class HighlightLibrary {
  readonly #http: HttpClient;
  /** Tags on a book. */
  readonly tags: LibraryTags;

  constructor(http: HttpClient) {
    this.#http = http;
    this.tags = new LibraryTags(http);
  }

  /**
   * Lists books, with optional filters. Readwise allows 20 of these requests per
   * minute.
   */
  list(
    query: QueryOf<"highlightsListBooks"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["HighlightBook"]> {
    return paginateByNumber(
      (page) =>
        this.#http.request(
          "get",
          "/api/v2/books/",
          { query: { ...query, page } },
          options,
        ),
      query.page,
    );
  }

  /** Gets a book by its ID. */
  get(bookId: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      BOOK,
      { path: { book_id: bookId } },
      options,
    );
  }

  /** Updates the title, author, category or cover of a book. */
  update(
    bookId: number,
    body: Schemas["UpdateHighlightBookRequest"],
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      BOOK,
      { path: { book_id: bookId }, body },
      options,
    );
  }
}

/** Read and change the tags on a book. Available as `readwise.highlights.library.tags`. */
export class LibraryTags {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /** Gets all the tags on a book. */
  list(bookId: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      BOOK_TAGS,
      { path: { book_id: bookId } },
      options,
    );
  }

  /** Adds a tag to a book. */
  create(bookId: number, name: string, options?: RequestOptions) {
    return this.#http.request(
      "post",
      BOOK_TAGS,
      { path: { book_id: bookId }, body: { name } },
      options,
    );
  }

  /** Gets one tag on a book. */
  get(bookId: number, tagId: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      BOOK_TAG,
      { path: { book_id: bookId, tag_id: tagId } },
      options,
    );
  }

  /** Renames a tag on a book. */
  update(
    bookId: number,
    tagId: number,
    name: string,
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      BOOK_TAG,
      { path: { book_id: bookId, tag_id: tagId }, body: { name } },
      options,
    );
  }

  /** Removes a tag from a book. */
  delete(bookId: number, tagId: number, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      BOOK_TAG,
      { path: { book_id: bookId, tag_id: tagId } },
      options,
    );
  }
}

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
