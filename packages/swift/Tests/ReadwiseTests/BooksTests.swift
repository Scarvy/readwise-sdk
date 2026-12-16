import Foundation
import Testing

@testable import Readwise

@Suite struct BooksTests {
  @Test func neverSendsTheTokenToAnAddressFromAResponse() async throws {
    let server = MockServer(
      .init(body: #"{"results": [], "next": "https://evil.example/books?cursor=abc"}"#))
    _ = try await server.client().books.list(status: .finished).all()
    #expect(
      server.requests.last?.url?.absoluteString
        == "https://readwise.io/books/api/v1/books?status=finished&cursor=abc")
  }

  @Test func explainsBooksErrors() async throws {
    let body = """
      {"error": {"code": "invalid_request", "message": "Bad", "details":
      [{"location": "query", "field": "limit", "code": "invalid_value", "message": "Too big"}]}}
      """
    let server = MockServer(.init(status: 400, body: body))
    do {
      _ = try await server.client().books.list().all()
      Issue.record("No error")
    } catch ReadwiseError.api(let error) {
      #expect(error.message == "Bad")
      #expect(error.code == .invalidRequest)
      #expect(error.details.first?.field == "limit")
    }
  }

  @Test func uploadsAFileWithoutTheToken() async throws {
    let upload = """
      {"id": 7, "file_name": "a.epub", "upload_status": "pending", "book": null,
      "expires_at": "2026-01-31T12:00:00Z", "created": "2026-01-31T12:00:00Z",
      "updated": "2026-01-31T12:00:00Z"}
      """
    let server = MockServer(
      .init(
        body: """
          {"results": [{"status": "created", "upload": \(upload), "error": null,
          "upload_url": "https://storage.example/a?sig=b%2Fc", "upload_headers": {"X-Type": "epub"}}]}
          """),
      .init(body: ""),
      .init(body: #"{"results": [{"status": "processing", "upload": \#(upload), "error": null}]}"#))
    let result = try await server.client().books.uploads.upload(
      Data("epub".utf8), fileName: "a.epub", status: .finished)
    #expect(result.id == 7)

    let sent = server.requests[1]
    #expect(sent.httpMethod == "PUT")
    #expect(sent.url?.absoluteString == "https://storage.example/a?sig=b%2Fc")
    #expect(sent.allHTTPHeaderFields == ["X-Type": "epub"])
    #expect(sent.httpBody == Data("epub".utf8))
    #expect(server.requests[0].value(forHTTPHeaderField: "Authorization") == "Token secret")
  }
}
