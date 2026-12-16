import Foundation

/// Read and change your books in the Books product. Available as `readwise.books`.
///
/// The Books API is experimental, so Readwise can change it without notice.
///
/// Methods that take several items return one result for each item. Some items can fail while
/// others succeed, so check `status` on each result.
public struct BooksAPI: Sendable {
  let http: HTTPClient

  /// Your lists of books.
  public var lists: BookListsAPI { BookListsAPI(http: http) }
  /// EPUB uploads.
  public var uploads: UploadsAPI { UploadsAPI(http: http) }
  /// Your reading sessions.
  public var sessions: ReadingSessionsAPI { ReadingSessionsAPI(http: http) }
  /// Your reading totals.
  public var stats: ReadingStatsAPI { ReadingStatsAPI(http: http) }
  /// Tokens that let an app or website show your books.
  public var publicTokens: PublicTokensAPI { PublicTokensAPI(http: http) }

  /// Lists your books, with optional filters.
  ///
  /// This includes deleted books unless you filter by `status`.
  public func list(
    status: BookStatus? = nil,
    ids: [Int]? = nil,
    productIDs: [String]? = nil,
    isbns: [String]? = nil,
    asins: [String]? = nil,
    isPrivate: Bool? = nil,
    listID: String? = nil,
    updatedAfter: Date? = nil,
    order: BookOrder? = nil,
    pageSize: Int? = nil
  ) -> PagedList<Book> {
    http.list(
      "/books/api/v1/books", cursor: "cursor",
      query: [
        "status": status?.rawValue,
        "ids": ids?.commaSeparated,
        "product_ids": productIDs?.commaSeparated,
        "isbns": isbns?.commaSeparated,
        "asins": asins?.commaSeparated,
        "is_private": isPrivate?.description,
        "list_id": listID,
        "updated_after": updatedAfter?.readwiseText,
        "order": order?.rawValue,
        "limit": pageSize?.description,
      ])
  }

  /// Adds up to 10 books.
  ///
  /// If you already have a book, Readwise updates it and returns the status `existing`.
  ///
  /// ```swift
  /// let results = try await readwise.books.create([
  ///   NewBook(product: ProductIdentity(isbn: "9780141439549"), status: .wantToRead)
  /// ])
  /// ```
  public func create(_ books: [NewBook]) async throws -> [CreateBookResult] {
    try await http.results(.post, "/books/api/v1/books", body: ["items": books])
  }

  /// Updates up to 100 books. Fields that you leave out stay the same.
  ///
  /// ```swift
  /// let results = try await readwise.books.update([
  ///   BookUpdate(id: 123, status: .finished, rating: .set(4.5), review: .clear)
  /// ])
  /// ```
  public func update(_ updates: [BookUpdate]) async throws -> [UpdateBookResult] {
    try await http.results(.patch, "/books/api/v1/books", body: ["items": updates])
  }

  /// Moves up to 100 books to the deleted shelf.
  ///
  /// To restore a book, give it another `status` with ``update(_:)``.
  public func delete(_ ids: [Int]) async throws -> [DeleteBookResult] {
    try await http.results(.delete, "/books/api/v1/books", query: ["ids": ids.commaSeparated])
  }
}

/// Organize your books into lists. Available as `readwise.books.lists`.
public struct BookListsAPI: Sendable {
  let http: HTTPClient

  /// Gets all your lists, with the most recently changed first.
  public func list() async throws -> [BookList] {
    try await http.results(.get, "/books/api/v1/lists")
  }

  /// Creates an empty list.
  @discardableResult
  public func create(name: String, description: String? = nil) async throws -> BookList {
    try await http.request(
      .post, "/books/api/v1/lists",
      body: ["name": name, "description": description].compactMapValues { $0 })
  }

  /// Changes the name or description of a list.
  @discardableResult
  public func update(
    _ id: String, name: String? = nil, description: String? = nil
  ) async throws -> BookList {
    try await http.request(
      .patch, "/books/api/v1/lists/\(percentEncode(id))",
      body: ["name": name, "description": description].compactMapValues { $0 })
  }

  /// Deletes a list. The books themselves are not deleted.
  ///
  /// - Returns: The deleted list.
  @discardableResult
  public func delete(_ id: String) async throws -> BookList {
    try await http.request(.delete, "/books/api/v1/lists/\(percentEncode(id))")
  }

  /// Adds up to 100 books to a list.
  public func addBooks(_ bookIDs: [Int], to id: String) async throws -> [ListMembershipResult] {
    try await http.results(
      .post, "/books/api/v1/lists/\(percentEncode(id))/books", body: ["ids": bookIDs])
  }

  /// Removes up to 100 books from a list. The books themselves are not deleted.
  public func removeBooks(
    _ bookIDs: [Int], from id: String
  ) async throws -> [ListMembershipResult] {
    try await http.results(
      .delete, "/books/api/v1/lists/\(percentEncode(id))/books",
      query: ["ids": bookIDs.commaSeparated])
  }
}

/// Upload EPUB files to Books. Available as `readwise.books.uploads`.
public struct UploadsAPI: Sendable {
  let http: HTTPClient

  /// Uploads an EPUB file and adds it to your books.
  ///
  /// Readwise processes the file after this method returns. The book is available when `list`
  /// shows the upload as `ready`.
  ///
  /// - Parameters:
  ///   - file: The contents of the file.
  ///   - fileName: The file name. It must end in `.epub`.
  ///   - status: The shelf for the new book. Readwise uses `wantToRead` if you leave this out.
  /// - Throws: ``ReadwiseError/uploadFailed(_:)`` if Readwise rejects the file.
  @discardableResult
  public func upload(
    _ file: Data, fileName: String, status: BookStatus? = nil
  ) async throws -> Upload {
    let started = try await create([NewUpload(fileName: fileName, size: file.count)]).first
    guard let upload = started?.upload,
      let address = started?.uploadURL.flatMap(URL.init(string:))
    else { throw ReadwiseError.uploadFailed(started?.error?.message ?? "no upload address") }

    // This goes to a storage service, so it must not include your token.
    var request = URLRequest(url: address, timeoutInterval: http.configuration.timeout)
    request.httpMethod = "PUT"
    request.httpBody = file
    for (name, value) in started?.uploadHeaders ?? [:] {
      request.setValue(value, forHTTPHeaderField: name)
    }
    let response: URLResponse
    do {
      response = try await http.transport(request).1
    } catch {
      try Task.checkCancellation()
      throw ReadwiseError.connection(error)
    }
    let code = (response as! HTTPURLResponse).statusCode
    guard 200..<300 ~= code else { throw ReadwiseError.uploadFailed("status \(code)") }

    let completed = try await complete([UploadCompletion(id: upload.id, status: status)]).first
    guard let upload = completed?.upload else {
      throw ReadwiseError.uploadFailed(completed?.error?.message ?? "no result")
    }
    return upload
  }

  /// Starts up to 10 uploads and returns a URL for each file.
  ///
  /// Send each file to its `uploadURL`, then call ``complete(_:)``. To do all of this in one
  /// step, use ``upload(_:fileName:status:)``.
  public func create(_ uploads: [NewUpload]) async throws -> [CreateUploadResult] {
    try await http.results(.post, "/books/api/v1/uploads", body: ["items": uploads])
  }

  /// Adds up to 10 uploaded files to your books.
  public func complete(_ uploads: [UploadCompletion]) async throws -> [CompleteUploadResult] {
    try await http.results(.post, "/books/api/v1/uploads/complete", body: ["items": uploads])
  }

  /// Lists your uploads, with optional filters.
  public func list(
    status: UploadStatus? = nil,
    ids: [Int]? = nil,
    updatedAfter: Date? = nil,
    order: UploadOrder? = nil,
    pageSize: Int? = nil
  ) -> PagedList<Upload> {
    http.list(
      "/books/api/v1/uploads", cursor: "cursor",
      query: [
        "upload_status": status?.rawValue,
        "ids": ids?.commaSeparated,
        "updated_after": updatedAfter?.readwiseText,
        "order": order?.rawValue,
        "limit": pageSize?.description,
      ])
  }
}

/// Read and record reading sessions. Available as `readwise.books.sessions`.
public struct ReadingSessionsAPI: Sendable {
  let http: HTTPClient

  /// Lists your reading sessions, with optional filters.
  public func list(
    ids: [Int]? = nil,
    bookIDs: [Int]? = nil,
    startedAfter: Date? = nil,
    startedBefore: Date? = nil,
    updatedAfter: Date? = nil,
    includeDeleted: Bool? = nil,
    order: ReadingSessionOrder? = nil,
    pageSize: Int? = nil
  ) -> PagedList<ReadingSession> {
    http.list(
      "/books/api/v1/sessions", cursor: "cursor",
      query: [
        "ids": ids?.commaSeparated,
        "book_ids": bookIDs?.commaSeparated,
        "started_after": startedAfter?.readwiseText,
        "started_before": startedBefore?.readwiseText,
        "updated_after": updatedAfter?.readwiseText,
        "include_deleted": includeDeleted?.description,
        "order": order?.rawValue,
        "limit": pageSize?.description,
      ])
  }

  /// Records up to 10 finished reading sessions.
  ///
  /// Each `format` needs its own start and end positions: `percentAtStart` and `percentAtEnd`
  /// for an ebook, `pageAtStart` and `pageAtEnd` for a paper book, or `secondsAtStart` and
  /// `secondsAtEnd` for an audiobook.
  ///
  /// Readwise does not check for duplicates. If you send a session twice, it is recorded twice.
  public func create(_ sessions: [NewReadingSession]) async throws -> [CreateSessionResult] {
    try await http.results(.post, "/books/api/v1/sessions", body: ["items": sessions])
  }

  /// Changes the captions of up to 100 sessions. A session must be in your feed to have a
  /// caption.
  public func update(_ updates: [ReadingSessionUpdate]) async throws -> [UpdateSessionResult] {
    try await http.results(.patch, "/books/api/v1/sessions", body: ["items": updates])
  }

  /// Deletes up to 100 sessions and removes the XP they earned.
  public func delete(_ ids: [Int]) async throws -> [DeleteSessionResult] {
    try await http.results(
      .delete, "/books/api/v1/sessions", query: ["ids": ids.commaSeparated])
  }
}

/// Read your reading totals. Available as `readwise.books.stats`.
public struct ReadingStatsAPI: Sendable {
  let http: HTTPClient

  /// Gets your reading totals for each day in a date range.
  ///
  /// The range can cover up to 366 days after `from`, and it includes both dates. Write the
  /// dates as `2026-01-31`.
  public func byDay(from: String, to: String) async throws -> [ReadingDay] {
    try await http.results(
      .get, "/books/api/v1/stats/sessions-by-day", query: ["from": from, "to": to])
  }

  /// Gets your reading totals for a year.
  ///
  /// - Parameter year: Leave this out to get the totals for all time.
  public func summary(year: Int? = nil) async throws -> StatsSummary {
    let period: StatsPeriod = year == nil ? .allTime : .year
    return try await http.request(
      .get, "/books/api/v1/stats/summary",
      query: ["period": period.rawValue, "year": year?.description])
  }
}

/// Manage the tokens that let an app or website show your books. Available as
/// `readwise.books.publicTokens`.
///
/// Use a token with ``ReadwisePublicFeed``.
public struct PublicTokensAPI: Sendable {
  let http: HTTPClient

  /// Creates a public token.
  ///
  /// This publishes your books and reading totals. Save the `token` value, because Readwise
  /// only returns it once.
  public func create(name: String? = nil) async throws -> CreatedPublicToken {
    try await http.request(
      .post, "/books/api/v1/public-tokens", body: ["name": name].compactMapValues { $0 })
  }

  /// Lists your public tokens, without their values.
  public func list(
    ids: [Int]? = nil, order: PublicTokenOrder? = nil, pageSize: Int? = nil
  ) -> PagedList<PublicToken> {
    http.list(
      "/books/api/v1/public-tokens", cursor: "cursor",
      query: [
        "ids": ids?.commaSeparated, "order": order?.rawValue, "limit": pageSize?.description,
      ])
  }

  /// Revokes a public token. Your data stays public until you revoke every token.
  ///
  /// - Returns: The revoked token.
  @discardableResult
  public func revoke(_ id: Int) async throws -> PublicToken {
    try await http.request(.delete, "/books/api/v1/public-tokens/\(id)")
  }
}
