import Foundation
import Testing

@testable import Readwise

@Suite struct ReaderTests {
  private func tags(_ names: String..., next: String) -> MockServer.Reply {
    let results = names.map { #"{"key": "\#($0)", "name": "\#($0)"}"# }.joined(separator: ",")
    return .init(body: #"{"results": [\#(results)], "nextPageCursor": \#(next)}"#)
  }

  @Test func loadsEveryPage() async throws {
    let server = MockServer(
      tags("a", "b", next: #""x+/=""#), tags(next: #""y""#), tags("c", next: "null"))
    var names: [String] = []
    for try await tag in server.client().reader.listTags() { names.append(tag.name) }
    #expect(names == ["a", "b", "c"])
    #expect(
      server.requests.map { $0.url!.query() } == [
        nil, "pageCursor=x%2B%2F%3D", "pageCursor=y",
      ])
  }

  @Test func tellsNewDocumentsFromExistingOnes() async throws {
    let body = #"{"id": "a", "url": "b"}"#
    let server = MockServer(.init(status: 201, body: body), .init(status: 200, body: body))
    let readwise = server.client()
    #expect(try await readwise.reader.save(NewDocument(url: "c")).isNew)
    let highlight = NewReaderHighlight(parentID: "a", content: "d")
    #expect(try await readwise.reader.highlight(highlight).isNew == false)
  }

  @Test func returnsNilForAMissingDocument() async throws {
    let server = MockServer()
    #expect(try await server.client().reader.get("a/b") == nil)
    #expect(try await server.client().reader.get("") == nil)
    #expect(server.requests.count == 1)
    #expect(server.requests.first?.url?.query() == "id=a%2Fb")
  }
}
