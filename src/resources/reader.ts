import type { Http, RequestOptions } from "../http.ts";
import { byPageCursor, type PagedList } from "../pagination.ts";
import type { QueryOf, Schemas } from "../types.ts";

/** Whether the request made something new, next to its id and URL. */
export type SaveResult = Schemas["SavedDocument"] & { created: boolean };

/** Documents in Reader (API v3). Highlights and notes are documents too. */
export class Reader {
  readonly #http: Http;
  constructor(http: Http) {
    this.#http = http;
  }

  /** Saves a document. `created` is false when Reader already had it. */
  save(
    document: Schemas["SaveDocumentRequest"],
    options?: RequestOptions,
  ): Promise<SaveResult> {
    return this.#save(document, options);
  }

  /** Highlights a passage of a document that is already in Reader. */
  highlight(
    highlight: Schemas["SaveHighlightRequest"],
    options?: RequestOptions,
  ): Promise<SaveResult> {
    return this.#save(highlight, options);
  }

  /**
   * Lists documents. Without a `location` this includes the feed, and it
   * includes highlights and notes, which have a `parent_id`.
   */
  list(
    query: QueryOf<"readerListDocuments"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["ReaderDocument"]> {
    return byPageCursor(
      (pageCursor: string | undefined) =>
        this.#http.request(
          "get",
          "/api/v3/list/",
          { query: { ...query, pageCursor } },
          options,
        ),
      query.pageCursor,
    );
  }

  /** Returns one document, or null when there is none with this id. */
  async get(
    id: string,
    query: Pick<
      QueryOf<"readerListDocuments">,
      "withHtmlContent" | "withRawSourceUrl"
    > = {},
    options?: RequestOptions,
  ): Promise<Schemas["ReaderDocument"] | null> {
    // Without an id the endpoint would list the whole library.
    if (!id) throw new TypeError("id is required");
    const { results } = await this.#http.request(
      "get",
      "/api/v3/list/",
      { query: { ...query, id } },
      options,
    );
    return results[0] ?? null;
  }

  update(
    document_id: string,
    body: Schemas["UpdateDocumentRequest"],
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      "/api/v3/update/{document_id}/",
      { path: { document_id }, body },
      options,
    );
  }

  /** Updates up to 50 documents. Check `success` on every result. */
  async bulkUpdate(
    updates: Schemas["BulkUpdateDocumentItem"][],
    options?: RequestOptions,
  ): Promise<Schemas["BulkUpdateDocumentResult"][]> {
    const { results } = await this.#http.request(
      "patch",
      "/api/v3/bulk_update/",
      { body: { updates } },
      options,
    );
    return results;
  }

  /** Deletes a document with its highlights and notes. */
  delete(document_id: string, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      "/api/v3/delete/{document_id}/",
      { path: { document_id } },
      options,
    );
  }

  /** Lists every document tag. Filter documents by a tag's `key`. */
  tags(options?: RequestOptions): PagedList<Schemas["ReaderTag"]> {
    return byPageCursor((pageCursor: string | undefined) =>
      this.#http.request(
        "get",
        "/api/v3/tags/",
        { query: { pageCursor } },
        options,
      ),
    );
  }

  async #save(
    body: Schemas["SaveDocumentRequest"] | Schemas["SaveHighlightRequest"],
    options?: RequestOptions,
  ): Promise<SaveResult> {
    const { status, data } = await this.#http.requestWithStatus(
      "post",
      "/api/v3/save/",
      { body },
      options,
    );
    return { ...data, created: status === 201 };
  }
}
