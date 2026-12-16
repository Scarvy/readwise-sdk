import Foundation
import Testing

@testable import Readwise

private typealias Call = @Sendable (ReadwiseClient) async throws -> Void

private let date = Date(timeIntervalSince1970: 1_800_000_000.5)

/// One call for each operation in the spec, with every parameter that the method accepts.
private let calls: [String: Call] = [
  "checkAuth": { readwise in _ = try await readwise.checkAuth() },
  "highlightsCreateHighlights": { readwise in
    try await readwise.highlights.create([
      NewHighlight(
        text: "a", title: "b", author: "c", imageURL: "d", sourceURL: "e", sourceType: "f",
        category: .books, note: "g", location: 1, locationType: .page, highlightedAt: date,
        highlightURL: "h")
    ])
  },
  "highlightsListHighlights": { readwise in
    _ = try await readwise.highlights.list(
      bookID: 1, updatedAfter: date, updatedBefore: date, highlightedAfter: date,
      highlightedBefore: date, pageSize: 10
    ).firstPage()
  },
  "highlightsGetHighlight": { readwise in _ = try await readwise.highlights.get(1) },
  "highlightsUpdateHighlight": { readwise in
    try await readwise.highlights.update(
      1, HighlightUpdate(text: "a", note: "b", location: 1, url: "c", color: .pink))
  },
  "highlightsDeleteHighlight": { readwise in try await readwise.highlights.delete(1) },
  "highlightsListHighlightTags": { readwise in
    _ = try await readwise.highlights.tags.list(highlightID: 1, pageSize: 10).firstPage()
  },
  "highlightsCreateHighlightTag": { readwise in
    try await readwise.highlights.tags.create(highlightID: 1, name: "a")
  },
  "highlightsGetHighlightTag": { readwise in
    _ = try await readwise.highlights.tags.get(highlightID: 1, tagID: 2)
  },
  "highlightsUpdateHighlightTag": { readwise in
    try await readwise.highlights.tags.update(highlightID: 1, tagID: 2, name: "a")
  },
  "highlightsDeleteHighlightTag": { readwise in
    try await readwise.highlights.tags.delete(highlightID: 1, tagID: 2)
  },
  "highlightsListBooks": { readwise in
    _ = try await readwise.highlights.library.list(
      category: .articles, source: "kindle", updatedAfter: date, updatedBefore: date,
      lastHighlightAfter: date, lastHighlightBefore: date, pageSize: 10
    ).firstPage()
  },
  "highlightsGetBook": { readwise in _ = try await readwise.highlights.library.get(1) },
  "highlightsUpdateBook": { readwise in
    try await readwise.highlights.library.update(
      1,
      LibraryBookUpdate(
        titleOverride: "a", authorOverride: "b", category: .tweets, coverImage: .clear))
  },
  "highlightsListBookTags": { readwise in
    _ = try await readwise.highlights.library.tags.list(bookID: 1)
  },
  "highlightsCreateBookTag": { readwise in
    try await readwise.highlights.library.tags.create(bookID: 1, name: "a")
  },
  "highlightsGetBookTag": { readwise in
    _ = try await readwise.highlights.library.tags.get(bookID: 1, tagID: 2)
  },
  "highlightsUpdateBookTag": { readwise in
    try await readwise.highlights.library.tags.update(bookID: 1, tagID: 2, name: "a")
  },
  "highlightsDeleteBookTag": { readwise in
    try await readwise.highlights.library.tags.delete(bookID: 1, tagID: 2)
  },
  "highlightsExportHighlights": { readwise in
    _ = try await readwise.highlights.export(
      updatedAfter: date, bookIDs: [1, 2], includeDeleted: true
    )
    .firstPage()
  },
  "highlightsGetDailyReview": { readwise in _ = try await readwise.highlights.dailyReview.get() },
  "highlightsCompleteDailyReview": { readwise in
    try await readwise.highlights.dailyReview.complete()
  },
  "readerSaveDocument": { readwise in
    try await readwise.reader.save(
      NewDocument(
        url: "a", html: "b", shouldCleanHTML: true, title: "c", author: "d", summary: "e",
        language: "en", publishedDate: "2026-01-31", imageURL: "f", location: .later,
        category: .article, savedUsing: "g", tags: ["h"], notes: "i"))
  },
  "readerListDocuments": { readwise in
    _ = try await readwise.reader.list(
      location: .later, category: .pdf, tags: ["a", "b"], updatedAfter: date, includeHTML: true,
      includeRawSourceURL: false, pageSize: 10
    ).firstPage()
  },
  "readerUpdateDocument": { readwise in
    try await readwise.reader.update(
      "a", DocumentUpdate(title: "b", seen: true, readingProgress: 0.5, tags: []))
  },
  "readerBulkUpdateDocuments": { readwise in
    _ = try await readwise.reader.bulkUpdate([BulkDocumentUpdate(id: "a", location: .archive)])
  },
  "readerDeleteDocument": { readwise in try await readwise.reader.delete("a") },
  "readerListTags": { readwise in _ = try await readwise.reader.listTags().firstPage() },
  "booksListBooks": { readwise in
    _ = try await readwise.books.list(
      status: .finished, ids: [1, 2], productIDs: ["a"], isbns: ["b"], asins: ["c"],
      isPrivate: false, listID: "d", updatedAfter: date, order: .createdDescending, pageSize: 10
    ).firstPage()
  },
  "booksCreateBooks": { readwise in
    _ = try await readwise.books.create([
      NewBook(
        product: ProductIdentity(isbn: "9780141439549"), status: .wantToRead,
        startedReadingAt: date, finishedReadingAt: date, rating: 4.5, review: "a",
        manualTotalPages: 1, manualTotalSeconds: 2)
    ])
  },
  "booksUpdateBooks": { readwise in
    _ = try await readwise.books.update([
      BookUpdate(id: 1, startedReadingAt: .set(date), rating: .set(4.5), review: .clear)
    ])
  },
  "booksDeleteBooks": { readwise in _ = try await readwise.books.delete([1, 2]) },
  "booksListLists": { readwise in _ = try await readwise.books.lists.list() },
  "booksCreateList": { readwise in
    try await readwise.books.lists.create(name: "a", description: "b")
  },
  "booksUpdateList": { readwise in try await readwise.books.lists.update("a", name: "b") },
  "booksDeleteList": { readwise in try await readwise.books.lists.delete("a") },
  "booksAddBooksToList": { readwise in _ = try await readwise.books.lists.addBooks([1], to: "a") },
  "booksRemoveBooksFromList": { readwise in
    _ = try await readwise.books.lists.removeBooks([1, 2], from: "a")
  },
  "booksCreateUploads": { readwise in
    _ = try await readwise.books.uploads.create([NewUpload(fileName: "a.epub", size: 1)])
  },
  "booksListUploads": { readwise in
    _ = try await readwise.books.uploads.list(
      status: .ready, ids: [1], updatedAfter: date, order: .updated, pageSize: 10
    ).firstPage()
  },
  "booksCompleteUploads": { readwise in
    _ = try await readwise.books.uploads.complete([UploadCompletion(id: 1, status: .finished)])
  },
  "booksListSessions": { readwise in
    _ = try await readwise.books.sessions.list(
      ids: [1], bookIDs: [2], startedAfter: date, startedBefore: date, updatedAfter: date,
      includeDeleted: true, order: .startedAtDescending, pageSize: 10
    ).firstPage()
  },
  "booksCreateSessions": { readwise in
    _ = try await readwise.books.sessions.create([
      NewReadingSession(
        bookID: 1, startedAt: date, endedAt: date, format: .paper, pageAtStart: 1, pageAtEnd: 2,
        device: DeviceInfo(model: "a", type: .eReader, vendor: "b"), publishToFeed: false)
    ])
  },
  "booksUpdateSessions": { readwise in
    _ = try await readwise.books.sessions.update([
      ReadingSessionUpdate(id: 1, caption: .clear), ReadingSessionUpdate(id: 2, caption: .set("a")),
    ])
  },
  "booksDeleteSessions": { readwise in _ = try await readwise.books.sessions.delete([1]) },
  "booksGetSessionsByDay": { readwise in
    _ = try await readwise.books.stats.byDay(from: "2026-01-01", to: "2026-01-31")
  },
  "booksGetStatsSummary": { readwise in _ = try await readwise.books.stats.summary(year: 2026) },
  "booksCreatePublicToken": { readwise in
    _ = try await readwise.books.publicTokens.create(name: "a")
  },
  "booksListPublicTokens": { readwise in
    _ = try await readwise.books.publicTokens.list(ids: [1], order: .created, pageSize: 10)
      .firstPage()
  },
  "booksRevokePublicToken": { readwise in try await readwise.books.publicTokens.revoke(1) },
  "booksListPublicBooks": { readwise in
    _ = try await publicFeed(readwise).books(
      status: .finished, year: 2026, order: .finishedReadingAtDescending, pageSize: 10
    ).firstPage()
  },
  "booksGetPublicStats": { readwise in _ = try await publicFeed(readwise).stats(year: 2026) },
]

private func publicFeed(_ client: ReadwiseClient) -> ReadwisePublicFeed {
  var feed = ReadwisePublicFeed(publicToken: "public", profileID: 5)
  feed.http = client.http
  return feed
}

@Suite struct OperationTests {
  @Test func coversEveryOperation() throws {
    #expect(Set(calls.keys) == Set(try Spec().operations.map(\.id)))
  }

  /// Sends each request, checks it against the spec, and decodes a response made from the spec.
  @Test(arguments: calls.keys.sorted(), [false, true])
  func matchesSpec(id: String, minimal: Bool) async throws {
    let spec = try Spec()
    let operation = try #require(spec.operations.first { $0.id == id })
    let sample = spec.sampleResponse(for: operation, minimal: minimal)
    let server = MockServer(
      .init(status: sample.status, body: try #require(String(bytes: sample.body, encoding: .utf8))))

    try await calls[id]!(server.client())

    let request = try #require(server.requests.first)
    #expect(server.requests.count == 1)
    #expect(spec.operation(for: request)?.id == id)
    #expect(spec.problems(with: request, for: operation) == [])
  }
}
