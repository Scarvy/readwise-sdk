import Foundation
import Testing

@testable import Readwise

private typealias Call = @Sendable (ReadwiseClient) async throws -> Void

private let date = Date(timeIntervalSince1970: 1_800_000_000.5)

/// One call for each operation in the spec, with every parameter that the method accepts.
private let calls: [String: Call] = [
  "checkAuth": { r in _ = try await r.checkAuth() },
  "highlightsCreateHighlights": { r in
    try await r.highlights.create([
      NewHighlight(
        text: "a", title: "b", author: "c", imageURL: "d", sourceURL: "e", sourceType: "f",
        category: .books, note: "g", location: 1, locationType: .page, highlightedAt: date,
        highlightURL: "h")
    ])
  },
  "highlightsListHighlights": { r in
    _ = try await r.highlights.list(
      bookID: 1, updatedAfter: date, updatedBefore: date, highlightedAfter: date,
      highlightedBefore: date, pageSize: 10
    ).firstPage()
  },
  "highlightsGetHighlight": { r in _ = try await r.highlights.get(1) },
  "highlightsUpdateHighlight": { r in
    try await r.highlights.update(
      1, HighlightUpdate(text: "a", note: "b", location: 1, url: "c", color: .pink))
  },
  "highlightsDeleteHighlight": { r in try await r.highlights.delete(1) },
  "highlightsListHighlightTags": { r in
    _ = try await r.highlights.tags.list(highlightID: 1, pageSize: 10).firstPage()
  },
  "highlightsCreateHighlightTag": { r in
    try await r.highlights.tags.create(highlightID: 1, name: "a")
  },
  "highlightsGetHighlightTag": { r in
    _ = try await r.highlights.tags.get(highlightID: 1, tagID: 2)
  },
  "highlightsUpdateHighlightTag": { r in
    try await r.highlights.tags.update(highlightID: 1, tagID: 2, name: "a")
  },
  "highlightsDeleteHighlightTag": { r in
    try await r.highlights.tags.delete(highlightID: 1, tagID: 2)
  },
  "highlightsListBooks": { r in
    _ = try await r.highlights.library.list(
      category: .articles, source: "kindle", updatedAfter: date, updatedBefore: date,
      lastHighlightAfter: date, lastHighlightBefore: date, pageSize: 10
    ).firstPage()
  },
  "highlightsGetBook": { r in _ = try await r.highlights.library.get(1) },
  "highlightsUpdateBook": { r in
    try await r.highlights.library.update(
      1,
      LibraryBookUpdate(
        titleOverride: "a", authorOverride: "b", category: .tweets, coverImage: .clear))
  },
  "highlightsListBookTags": { r in _ = try await r.highlights.library.tags.list(bookID: 1) },
  "highlightsCreateBookTag": { r in
    try await r.highlights.library.tags.create(bookID: 1, name: "a")
  },
  "highlightsGetBookTag": { r in
    _ = try await r.highlights.library.tags.get(bookID: 1, tagID: 2)
  },
  "highlightsUpdateBookTag": { r in
    try await r.highlights.library.tags.update(bookID: 1, tagID: 2, name: "a")
  },
  "highlightsDeleteBookTag": { r in
    try await r.highlights.library.tags.delete(bookID: 1, tagID: 2)
  },
  "highlightsExportHighlights": { r in
    _ = try await r.highlights.export(updatedAfter: date, bookIDs: [1, 2], includeDeleted: true)
      .firstPage()
  },
  "highlightsGetDailyReview": { r in _ = try await r.highlights.dailyReview.get() },
  "highlightsCompleteDailyReview": { r in try await r.highlights.dailyReview.complete() },
  "readerSaveDocument": { r in
    try await r.reader.save(
      NewDocument(
        url: "a", html: "b", shouldCleanHTML: true, title: "c", author: "d", summary: "e",
        language: "en", publishedDate: "2026-01-31", imageURL: "f", location: .later,
        category: .article, savedUsing: "g", tags: ["h"], notes: "i"))
  },
  "readerListDocuments": { r in
    _ = try await r.reader.list(
      location: .later, category: .pdf, tags: ["a", "b"], updatedAfter: date, includeHTML: true,
      includeRawSourceURL: false, pageSize: 10
    ).firstPage()
  },
  "readerUpdateDocument": { r in
    try await r.reader.update(
      "a", DocumentUpdate(title: "b", seen: true, readingProgress: 0.5, tags: []))
  },
  "readerBulkUpdateDocuments": { r in
    _ = try await r.reader.bulkUpdate([BulkDocumentUpdate(id: "a", location: .archive)])
  },
  "readerDeleteDocument": { r in try await r.reader.delete("a") },
  "readerListTags": { r in _ = try await r.reader.listTags().firstPage() },
  "booksListBooks": { r in
    _ = try await r.books.list(
      status: .finished, ids: [1, 2], productIDs: ["a"], isbns: ["b"], asins: ["c"],
      isPrivate: false, listID: "d", updatedAfter: date, order: .createdDescending, pageSize: 10
    ).firstPage()
  },
  "booksCreateBooks": { r in
    _ = try await r.books.create([
      NewBook(
        product: ProductIdentity(isbn: "9780141439549"), status: .wantToRead,
        startedReadingAt: date, finishedReadingAt: date, rating: 4.5, review: "a",
        manualTotalPages: 1, manualTotalSeconds: 2)
    ])
  },
  "booksUpdateBooks": { r in
    _ = try await r.books.update([
      BookUpdate(id: 1, startedReadingAt: .set(date), rating: .set(4.5), review: .clear)
    ])
  },
  "booksDeleteBooks": { r in _ = try await r.books.delete([1, 2]) },
  "booksListLists": { r in _ = try await r.books.lists.list() },
  "booksCreateList": { r in try await r.books.lists.create(name: "a", description: "b") },
  "booksUpdateList": { r in try await r.books.lists.update("a", name: "b") },
  "booksDeleteList": { r in try await r.books.lists.delete("a") },
  "booksAddBooksToList": { r in _ = try await r.books.lists.addBooks([1], to: "a") },
  "booksRemoveBooksFromList": { r in
    _ = try await r.books.lists.removeBooks([1, 2], from: "a")
  },
  "booksCreateUploads": { r in
    _ = try await r.books.uploads.create([NewUpload(fileName: "a.epub", size: 1)])
  },
  "booksListUploads": { r in
    _ = try await r.books.uploads.list(
      status: .ready, ids: [1], updatedAfter: date, order: .updated, pageSize: 10
    ).firstPage()
  },
  "booksCompleteUploads": { r in
    _ = try await r.books.uploads.complete([UploadCompletion(id: 1, status: .finished)])
  },
  "booksListSessions": { r in
    _ = try await r.books.sessions.list(
      ids: [1], bookIDs: [2], startedAfter: date, startedBefore: date, updatedAfter: date,
      includeDeleted: true, order: .startedAtDescending, pageSize: 10
    ).firstPage()
  },
  "booksCreateSessions": { r in
    _ = try await r.books.sessions.create([
      NewReadingSession(
        bookID: 1, startedAt: date, endedAt: date, format: .paper, pageAtStart: 1, pageAtEnd: 2,
        device: DeviceInfo(model: "a", type: .eReader, vendor: "b"), publishToFeed: false)
    ])
  },
  "booksUpdateSessions": { r in
    _ = try await r.books.sessions.update([
      ReadingSessionUpdate(id: 1, caption: .clear), ReadingSessionUpdate(id: 2, caption: .set("a")),
    ])
  },
  "booksDeleteSessions": { r in _ = try await r.books.sessions.delete([1]) },
  "booksGetSessionsByDay": { r in
    _ = try await r.books.stats.byDay(from: "2026-01-01", to: "2026-01-31")
  },
  "booksGetStatsSummary": { r in _ = try await r.books.stats.summary(year: 2026) },
  "booksCreatePublicToken": { r in _ = try await r.books.publicTokens.create(name: "a") },
  "booksListPublicTokens": { r in
    _ = try await r.books.publicTokens.list(ids: [1], order: .created, pageSize: 10).firstPage()
  },
  "booksRevokePublicToken": { r in try await r.books.publicTokens.revoke(1) },
  "booksListPublicBooks": { r in
    _ = try await publicFeed(r).books(
      status: .finished, year: 2026, order: .finishedReadingAtDescending, pageSize: 10
    ).firstPage()
  },
  "booksGetPublicStats": { r in _ = try await publicFeed(r).stats(year: 2026) },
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
      .init(status: sample.status, body: String(decoding: sample.body, as: UTF8.self)))

    try await calls[id]!(server.client())

    let request = try #require(server.requests.first)
    #expect(server.requests.count == 1)
    #expect(spec.operation(for: request)?.id == id)
    #expect(spec.problems(with: request, for: operation) == [])
  }
}
