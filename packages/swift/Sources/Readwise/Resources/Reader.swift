import Foundation

/// A document or highlight that you saved to Reader.
public struct SaveResult: Hashable, Sendable, Identifiable {
  public let id: String
  /// The address of the document in Reader.
  public let url: String
  /// False if it was already in Reader.
  public let isNew: Bool
}

/// Save, read and change documents in Reader. Available as `readwise.reader`.
///
/// Highlights and notes in Reader are also documents. Their `parentID` is the ID of the
/// document or highlight that they belong to.
public struct ReaderAPI: Sendable {
  let http: HTTPClient

  /// Saves a document to Reader.
  ///
  /// If you leave out `html`, Reader downloads the page from the URL.
  ///
  /// ```swift
  /// let article = try await readwise.reader.save(
  ///   NewDocument(url: "https://example.com/article", tags: ["to-read"]))
  /// ```
  @discardableResult
  public func save(_ document: NewDocument) async throws -> SaveResult {
    try await save(body: document)
  }

  /// Highlights a passage in a document that is already in Reader.
  ///
  /// The `content` must match the text of the document.
  ///
  /// - Throws: ``ReadwiseError/api(_:)`` with status 400 if the passage is not found.
  @discardableResult
  public func highlight(_ highlight: NewReaderHighlight) async throws -> SaveResult {
    try await save(body: highlight)
  }

  /// Lists documents, with optional filters.
  ///
  /// Without filters, the list includes your feed, highlights and notes. Readwise allows 20 of
  /// these requests per minute.
  ///
  /// ```swift
  /// for try await document in readwise.reader.list(location: .later) {
  ///   print(document.title ?? document.url)
  /// }
  /// ```
  public func list(
    location: ReaderLocation? = nil,
    category: ReaderCategory? = nil,
    tags: [String] = [],
    updatedAfter: Date? = nil,
    includeHTML: Bool? = nil,
    includeRawSourceURL: Bool? = nil,
    pageSize: Int? = nil
  ) -> PagedList<ReaderDocument> {
    http.list(
      "/api/v3/list/", cursor: "pageCursor",
      query: [
        "location": location?.rawValue,
        "category": category?.rawValue,
        "updatedAfter": updatedAfter?.readwiseText,
        "withHtmlContent": includeHTML?.description,
        "withRawSourceUrl": includeRawSourceURL?.description,
        "limit": pageSize?.description,
      ],
      tags: tags)
  }

  /// Gets a document by its ID.
  ///
  /// - Returns: The document, or `nil` if it does not exist.
  public func get(
    _ id: String, includeHTML: Bool? = nil, includeRawSourceURL: Bool? = nil
  ) async throws -> ReaderDocument? {
    // Without an ID the endpoint would list the whole library.
    guard !id.isEmpty else { return nil }
    let documents: [ReaderDocument] = try await http.results(
      .get, "/api/v3/list/",
      query: [
        "id": id,
        "withHtmlContent": includeHTML?.description,
        "withRawSourceUrl": includeRawSourceURL?.description,
      ])
    return documents.first
  }

  /// Updates a document. Fields that you leave out stay the same.
  ///
  /// If you pass `tags`, they replace all the existing tags. On a highlight, you can only
  /// change `notes` and `tags`.
  @discardableResult
  public func update(_ id: String, _ changes: DocumentUpdate) async throws -> SavedDocument {
    try await http.request(.patch, "/api/v3/update/\(percentEncode(id))/", body: changes)
  }

  /// Updates up to 50 documents in one request.
  ///
  /// Some updates can fail while others succeed, so check `success` on each result.
  public func bulkUpdate(
    _ updates: [BulkDocumentUpdate]
  ) async throws -> [BulkUpdateDocumentResult] {
    try await http.results(
      .patch, "/api/v3/bulk_update/", body: ["updates": updates])
  }

  /// Deletes a document, including its highlights and notes.
  public func delete(_ id: String) async throws {
    try await http.send(.delete, "/api/v3/delete/\(percentEncode(id))/")
  }

  /// Lists the tags in Reader. To find the documents with a tag, pass its `key` to `list`.
  public func listTags() -> PagedList<ReaderTag> {
    http.list("/api/v3/tags/", cursor: "pageCursor")
  }

  private func save(body: any Encodable) async throws -> SaveResult {
    let (data, status) = try await http.send(.post, "/api/v3/save/", body: body)
    let document: SavedDocument = try http.decode(data)
    return SaveResult(id: document.id, url: document.url, isNew: status == 201)
  }
}
