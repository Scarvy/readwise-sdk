import Foundation

/// Create, read and change highlights. Available as `readwise.highlights`.
public struct HighlightsAPI: Sendable {
  let http: HTTPClient

  /// Tags on a highlight.
  public var tags: HighlightTagsAPI { HighlightTagsAPI(http: http) }
  /// The books, articles, tweets and podcasts that your highlights come from.
  public var library: LibraryAPI { LibraryAPI(http: http) }
  /// Your daily review.
  public var dailyReview: DailyReviewAPI { DailyReviewAPI(http: http) }

  /// Creates one or more highlights.
  ///
  /// Readwise ignores a highlight with the same title, author, text and source URL as an
  /// existing one.
  ///
  /// ```swift
  /// try await readwise.highlights.create([
  ///   NewHighlight(text: "Call me Ishmael.", title: "Moby Dick", author: "Herman Melville")
  /// ])
  /// ```
  ///
  /// - Returns: The books that the highlights were added to.
  @discardableResult
  public func create(_ highlights: [NewHighlight]) async throws -> [SavedLibraryBook] {
    try await http.request(.post, "/api/v2/highlights/", body: ["highlights": highlights])
  }

  /// Lists highlights, with optional filters.
  ///
  /// Readwise allows 20 of these requests per minute. To read a whole library, use
  /// ``export(updatedAfter:bookIDs:includeDeleted:)`` instead.
  public func list(
    bookID: Int? = nil,
    updatedAfter: Date? = nil,
    updatedBefore: Date? = nil,
    highlightedAfter: Date? = nil,
    highlightedBefore: Date? = nil,
    pageSize: Int? = nil
  ) -> PagedList<Highlight> {
    http.list(
      "/api/v2/highlights/", cursor: "page",
      query: [
        "book_id": bookID?.description,
        "updated__gt": updatedAfter?.readwiseText,
        "updated__lt": updatedBefore?.readwiseText,
        "highlighted_at__gt": highlightedAfter?.readwiseText,
        "highlighted_at__lt": highlightedBefore?.readwiseText,
        "page_size": pageSize?.description,
      ])
  }

  /// Exports books together with their highlights.
  ///
  /// This is the best way to copy a whole library. To keep the copy up to date, pass the time
  /// of your last export as `updatedAfter`.
  ///
  /// ```swift
  /// let changes = try await readwise.highlights.export(updatedAfter: lastExport).all()
  /// ```
  public func export(
    updatedAfter: Date? = nil,
    bookIDs: [Int]? = nil,
    includeDeleted: Bool? = nil
  ) -> PagedList<ExportedBook> {
    http.list(
      "/api/v2/export/", cursor: "pageCursor",
      query: [
        "updatedAfter": updatedAfter?.readwiseText,
        "ids": bookIDs?.commaSeparated,
        "includeDeleted": includeDeleted?.description,
      ])
  }

  /// Gets a highlight by its ID.
  public func get(_ id: Int) async throws -> Highlight {
    try await http.request(.get, "/api/v2/highlights/\(id)/")
  }

  /// Updates a highlight. Fields that you leave out stay the same.
  @discardableResult
  public func update(_ id: Int, _ changes: HighlightUpdate) async throws -> Highlight {
    try await http.request(.patch, "/api/v2/highlights/\(id)/", body: changes)
  }

  /// Deletes a highlight.
  public func delete(_ id: Int) async throws {
    try await http.send(.delete, "/api/v2/highlights/\(id)/")
  }
}

/// Read and change the tags on a highlight. Available as `readwise.highlights.tags`.
public struct HighlightTagsAPI: Sendable {
  let http: HTTPClient

  /// Lists the tags on a highlight.
  public func list(highlightID: Int, pageSize: Int? = nil) -> PagedList<HighlightTag> {
    http.list(
      "/api/v2/highlights/\(highlightID)/tags/", cursor: "page",
      query: ["page_size": pageSize?.description])
  }

  /// Adds a tag to a highlight.
  @discardableResult
  public func create(highlightID: Int, name: String) async throws -> HighlightTag {
    try await http.request(
      .post, "/api/v2/highlights/\(highlightID)/tags/", body: ["name": name])
  }

  /// Gets one tag on a highlight.
  public func get(highlightID: Int, tagID: Int) async throws -> HighlightTag {
    try await http.request(.get, "/api/v2/highlights/\(highlightID)/tags/\(tagID)/")
  }

  /// Renames a tag on a highlight.
  @discardableResult
  public func update(highlightID: Int, tagID: Int, name: String) async throws -> HighlightTag {
    try await http.request(
      .patch, "/api/v2/highlights/\(highlightID)/tags/\(tagID)/", body: ["name": name])
  }

  /// Removes a tag from a highlight.
  public func delete(highlightID: Int, tagID: Int) async throws {
    try await http.send(.delete, "/api/v2/highlights/\(highlightID)/tags/\(tagID)/")
  }
}

/// Read and change your library: the books, articles, tweets and podcasts that your highlights
/// come from. Available as `readwise.highlights.library`.
///
/// The API calls each of these a book, whatever its type. For the Books product, use
/// `readwise.books`.
public struct LibraryAPI: Sendable {
  let http: HTTPClient

  /// Tags on a book.
  public var tags: LibraryTagsAPI { LibraryTagsAPI(http: http) }

  /// Lists books, with optional filters. Readwise allows 20 of these requests per minute.
  public func list(
    category: LibraryCategory? = nil,
    source: String? = nil,
    updatedAfter: Date? = nil,
    updatedBefore: Date? = nil,
    lastHighlightAfter: Date? = nil,
    lastHighlightBefore: Date? = nil,
    pageSize: Int? = nil
  ) -> PagedList<LibraryBook> {
    http.list(
      "/api/v2/books/", cursor: "page",
      query: [
        "category": category?.rawValue,
        "source": source,
        "updated__gt": updatedAfter?.readwiseText,
        "updated__lt": updatedBefore?.readwiseText,
        "last_highlight_at__gt": lastHighlightAfter?.readwiseText,
        "last_highlight_at__lt": lastHighlightBefore?.readwiseText,
        "page_size": pageSize?.description,
      ])
  }

  /// Gets a book by its ID.
  public func get(_ id: Int) async throws -> LibraryBook {
    try await http.request(.get, "/api/v2/books/\(id)/")
  }

  /// Updates the title, author, category or cover of a book.
  @discardableResult
  public func update(_ id: Int, _ changes: LibraryBookUpdate) async throws -> LibraryBook {
    try await http.request(.patch, "/api/v2/books/\(id)/", body: changes)
  }
}

/// Read and change the tags on a book. Available as `readwise.highlights.library.tags`.
public struct LibraryTagsAPI: Sendable {
  let http: HTTPClient

  /// Gets all the tags on a book.
  public func list(bookID: Int) async throws -> [HighlightTag] {
    try await http.request(.get, "/api/v2/books/\(bookID)/tags/")
  }

  /// Adds a tag to a book.
  @discardableResult
  public func create(bookID: Int, name: String) async throws -> HighlightTag {
    try await http.request(.post, "/api/v2/books/\(bookID)/tags/", body: ["name": name])
  }

  /// Gets one tag on a book.
  public func get(bookID: Int, tagID: Int) async throws -> HighlightTag {
    try await http.request(.get, "/api/v2/books/\(bookID)/tags/\(tagID)/")
  }

  /// Renames a tag on a book.
  @discardableResult
  public func update(bookID: Int, tagID: Int, name: String) async throws -> HighlightTag {
    try await http.request(
      .patch, "/api/v2/books/\(bookID)/tags/\(tagID)/", body: ["name": name])
  }

  /// Removes a tag from a book.
  public func delete(bookID: Int, tagID: Int) async throws {
    try await http.send(.delete, "/api/v2/books/\(bookID)/tags/\(tagID)/")
  }
}

/// Read and complete the daily review. Available as `readwise.highlights.dailyReview`.
public struct DailyReviewAPI: Sendable {
  let http: HTTPClient

  /// Gets the latest daily review.
  ///
  /// - Throws: ``ReadwiseError/api(_:)`` with status 404 if there is no review.
  public func get() async throws -> DailyReview {
    try await http.request(.get, "/api/v2/review/")
  }

  /// Marks the daily review as complete.
  @discardableResult
  public func complete() async throws -> CompletedDailyReview {
    try await http.request(.post, "/api/v2/review/complete/")
  }
}
