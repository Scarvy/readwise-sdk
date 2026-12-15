import type { Http, RequestOptions } from "../http.ts";
import { byPageCursor, byPageNumber, type PagedList } from "../pagination.ts";
import type { QueryOf, Schemas } from "../types.ts";

const HIGHLIGHT = "/api/v2/highlights/{highlight_id}/";
const HIGHLIGHT_TAGS = "/api/v2/highlights/{highlight_id}/tags/";
const HIGHLIGHT_TAG = "/api/v2/highlights/{highlight_id}/tags/{tag_id}/";
const BOOK = "/api/v2/books/{book_id}/";
const BOOK_TAGS = "/api/v2/books/{book_id}/tags/";
const BOOK_TAG = "/api/v2/books/{book_id}/tags/{tag_id}/";

/** Readwise highlights (API v2). */
export class Highlights {
  readonly #http: Http;
  /** Tags on a highlight. */
  readonly tags: HighlightTags;
  /** The books, articles, tweets and podcasts your highlights come from. */
  readonly books: HighlightBooks;

  constructor(http: Http) {
    this.#http = http;
    this.tags = new HighlightTags(http);
    this.books = new HighlightBooks(http);
  }

  /**
   * Creates one or more highlights and returns the books they were added to.
   * Highlights with the same title, author, text and source_url are not
   * duplicated.
   */
  create(
    highlights: Schemas["CreateHighlight"] | Schemas["CreateHighlight"][],
    options?: RequestOptions,
  ): Promise<Schemas["CreatedHighlightsBook"][]> {
    const body = { highlights: [highlights].flat() };
    return this.#http.request("post", "/api/v2/highlights/", { body }, options);
  }

  /** Lists highlights. Limited to 20 requests a minute; see also `export`. */
  list(
    query: QueryOf<"readwiseListHighlights"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["ReadwiseHighlight"]> {
    return byPageNumber(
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
   * Exports books with their highlights. This is the fastest way to read a
   * whole library, or everything after `updatedAfter`.
   */
  export(
    query: QueryOf<"readwiseExportHighlights"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["ExportedBook"]> {
    return byPageCursor(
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

  get(highlight_id: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      HIGHLIGHT,
      { path: { highlight_id } },
      options,
    );
  }

  update(
    highlight_id: number,
    body: Schemas["UpdateHighlightRequest"],
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      HIGHLIGHT,
      { path: { highlight_id }, body },
      options,
    );
  }

  delete(highlight_id: number, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      HIGHLIGHT,
      { path: { highlight_id } },
      options,
    );
  }
}

export class HighlightTags {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  list(
    highlight_id: number,
    query: QueryOf<"readwiseListHighlightTags"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["ReadwiseTag"]> {
    return byPageNumber(
      (page) =>
        this.#http.request(
          "get",
          HIGHLIGHT_TAGS,
          { path: { highlight_id }, query: { ...query, page } },
          options,
        ),
      query.page,
    );
  }

  create(highlight_id: number, name: string, options?: RequestOptions) {
    return this.#http.request(
      "post",
      HIGHLIGHT_TAGS,
      { path: { highlight_id }, body: { name } },
      options,
    );
  }

  get(highlight_id: number, tag_id: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      HIGHLIGHT_TAG,
      { path: { highlight_id, tag_id } },
      options,
    );
  }

  /** Renames a tag. */
  update(
    highlight_id: number,
    tag_id: number,
    name: string,
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      HIGHLIGHT_TAG,
      { path: { highlight_id, tag_id }, body: { name } },
      options,
    );
  }

  delete(highlight_id: number, tag_id: number, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      HIGHLIGHT_TAG,
      { path: { highlight_id, tag_id } },
      options,
    );
  }
}

/** Sources of highlights (API v2). Not the Readwise Books library. */
export class HighlightBooks {
  readonly #http: Http;
  /** Tags on a book. */
  readonly tags: HighlightBookTags;

  constructor(http: Http) {
    this.#http = http;
    this.tags = new HighlightBookTags(http);
  }

  /** Lists books. Limited to 20 requests a minute. */
  list(
    query: QueryOf<"readwiseListBooks"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["ReadwiseBook"]> {
    return byPageNumber(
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

  get(book_id: number, options?: RequestOptions) {
    return this.#http.request("get", BOOK, { path: { book_id } }, options);
  }

  update(
    book_id: number,
    body: Schemas["UpdateReadwiseBookRequest"],
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      BOOK,
      { path: { book_id }, body },
      options,
    );
  }
}

export class HighlightBookTags {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  /** Returns every tag of the book. This endpoint is not paginated. */
  list(book_id: number, options?: RequestOptions) {
    return this.#http.request("get", BOOK_TAGS, { path: { book_id } }, options);
  }

  create(book_id: number, name: string, options?: RequestOptions) {
    return this.#http.request(
      "post",
      BOOK_TAGS,
      { path: { book_id }, body: { name } },
      options,
    );
  }

  get(book_id: number, tag_id: number, options?: RequestOptions) {
    return this.#http.request(
      "get",
      BOOK_TAG,
      { path: { book_id, tag_id } },
      options,
    );
  }

  /** Renames a tag. */
  update(
    book_id: number,
    tag_id: number,
    name: string,
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      BOOK_TAG,
      { path: { book_id, tag_id }, body: { name } },
      options,
    );
  }

  delete(book_id: number, tag_id: number, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      BOOK_TAG,
      { path: { book_id, tag_id } },
      options,
    );
  }
}
