import Foundation
import Testing

@testable import Readwise

@Suite struct ClientTests {
  @Test func waitsWhenRateLimited() async throws {
    let server = MockServer(
      .init(status: 429, headers: ["retry-after": "7"]), .init(status: 204, body: ""))
    try await server.client().http.send(.delete, "/a")
    #expect(server.waits == [7])
  }

  @Test func doesNotWaitTooLong() async throws {
    let server = MockServer(.init(status: 429, headers: ["Retry-After": "3600"]))
    await #expect {
      try await server.client().http.send(.delete, "/a")
    } throws: {
      guard case ReadwiseError.rateLimited(retryAfter: 3600) = $0 else { return false }
      return true
    }
    #expect(server.waits == [])
  }

  @Test(arguments: [
    MockServer.Reply(status: 502, body: "<html>"), .init(error: URLError(.networkConnectionLost)),
  ])
  func repeatsOnlyReads(failure: MockServer.Reply) async throws {
    let reads = MockServer(failure, failure)
    _ = try await reads.client().http.send(.get, "/a")
    #expect(reads.waits == [0.5, 1])

    let writes = MockServer(failure)
    await #expect(throws: ReadwiseError.self) { try await writes.client().http.send(.delete, "/a") }
    #expect(writes.requests.count == 1)
  }

  @Test func stopsRetrying() async throws {
    let server = MockServer(.init(status: 500), .init(status: 500), .init(status: 500))
    await #expect(throws: ReadwiseError.self) {
      try await server.client(Configuration(maxRetries: 1)).http.send(.get, "/a")
    }
    #expect(server.requests.count == 2)
  }

  @Test func canBeCancelled() async throws {
    var client = ReadwiseClient(token: "a")
    client.http.transport = { _ in
      try await Task.sleep(for: .seconds(60))
      throw URLError(.timedOut)
    }
    let readwise = client
    let task = Task { try await readwise.checkAuth() }
    task.cancel()
    await #expect(throws: CancellationError.self) { try await task.value }
  }

  @Test(arguments: [
    (#"{"detail": "Not found."}"#, "Not found."),
    (#"{"text":["This field is required."]}"#, #"{"text":["This field is required."]}"#),
    ("<html>", nil),
  ])
  func explainsErrors(body: String, message: String?) async throws {
    let server = MockServer(.init(status: 400, body: body))
    do {
      _ = try await server.client().http.send(.get, "/a")
      Issue.record("No error")
    } catch ReadwiseError.api(let error) {
      #expect(error.status == 400)
      #expect(error.message == message)
    }
  }

  @Test func reportsAnInvalidToken() async throws {
    #expect(try await MockServer(.init(status: 401)).client().checkAuth() == false)
  }
}
