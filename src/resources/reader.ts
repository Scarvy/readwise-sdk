import type { HttpClient, RequestOptions } from "../http.ts";
import { paginateByCursor, type PagedList } from "../pagination.ts";
import type { QueryOf, Schemas } from "../types.ts";

/** A saved document or highlight. */
export type SaveResult = Schemas["SavedDocument"] & {
  /** False if it was already in Reader. */
  created: boolean;
};

/**
 * Save, read and change documents in Reader. Available as `readwise.reader`.
 *
 * Highlights and notes in Reader are also documents. Their `parent_id` is the ID of
 * the document or highlight that they belong to.
 */
export class Reader {
  readonly #http: HttpClient;
  constructor(http: HttpClient) {
    this.#http = http;
  }

  /**
   * Saves a document to Reader.
   *
   * If you leave out `html`, Reader downloads the page from the URL.
   *
   * @example
   * ```ts
   * const { id, created } = await readwise.reader.save({
   *   url: "https://example.com/article",
   *   tags: ["to-read"],
   * });
   * ```
   */
  save(
    document: Schemas["SaveDocumentRequest"],
    options?: RequestOptions,
  ): Promise<SaveResult> {
    return this.#save(document, options);
  }

  /**
   * Highlights a passage in a document that is already in Reader.
   *
   * The `content` must match the text of the document.
   *
   * @throws {@link ReadwiseAPIError} with status 400 if the passage is not found.
   */
  highlight(
    highlight: Schemas["SaveHighlightRequest"],
    options?: RequestOptions,
  ): Promise<SaveResult> {
    return this.#save(highlight, options);
  }

  /**
   * Lists documents, with optional filters.
   *
   * Without filters, the list includes your feed, highlights and notes. Readwise
   * allows 20 of these requests per minute.
   *
   * @example
   * ```ts
   * for await (const document of readwise.reader.list({ location: "later" })) {
   *   console.log(document.title);
   * }
   * ```
   */
  list(
    query: QueryOf<"readerListDocuments"> = {},
    options?: RequestOptions,
  ): PagedList<Schemas["ReaderDocument"]> {
    return paginateByCursor(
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

  /**
   * Gets a document by its ID.
   *
   * @returns The document, or `null` if it does not exist.
   */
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

  /**
   * Updates a document. Fields that you leave out stay the same.
   *
   * If you pass `tags`, they replace all the existing tags. On a highlight, you can
   * only change `notes` and `tags`.
   */
  update(
    documentId: string,
    body: Schemas["UpdateDocumentRequest"],
    options?: RequestOptions,
  ) {
    return this.#http.request(
      "patch",
      "/api/v3/update/{document_id}/",
      { path: { document_id: documentId }, body },
      options,
    );
  }

  /**
   * Updates up to 50 documents in one request.
   *
   * Some updates can fail while others succeed, so check `success` on each result.
   */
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

  /** Deletes a document, including its highlights and notes. */
  delete(documentId: string, options?: RequestOptions) {
    return this.#http.request(
      "delete",
      "/api/v3/delete/{document_id}/",
      { path: { document_id: documentId } },
      options,
    );
  }

  /**
   * Lists the tags in Reader. To find the documents with a tag, pass its `key` to
   * {@link Reader.list}.
   */
  listTags(options?: RequestOptions): PagedList<Schemas["ReaderTag"]> {
    return paginateByCursor((pageCursor: string | undefined) =>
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
