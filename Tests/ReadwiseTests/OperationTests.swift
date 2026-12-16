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
]

@Suite struct OperationTests {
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
