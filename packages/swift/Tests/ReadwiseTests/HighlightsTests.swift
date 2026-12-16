import Foundation
import Testing

@testable import Readwise

@Suite struct HighlightsTests {
  @Test func followsNumericCursors() async throws {
    let server = MockServer(
      .init(body: #"{"results": [], "nextPageCursor": 12345}"#),
      .init(body: #"{"results": [], "nextPageCursor": null}"#))
    _ = try await server.client().highlights.export().all()
    #expect(server.requests.last?.url?.query() == "pageCursor=12345")
  }

  @Test func followsPageNumbers() async throws {
    let server = MockServer(
      .init(body: #"{"results": [], "next": "https://readwise.io/api/v2/highlights/?page=2"}"#))
    _ = try await server.client().highlights.list().all()
    #expect(server.requests.map { $0.url!.query() } == [nil, "page=2"])
  }
}
