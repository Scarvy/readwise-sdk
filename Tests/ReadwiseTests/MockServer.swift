import Foundation

@testable import Readwise

/// Answers requests in place of Readwise, and records them.
final class MockServer: @unchecked Sendable {
  struct Reply {
    var status = 200
    var headers: [String: String] = [:]
    var body = #"{"results": []}"#
    var error: (any Error)?
  }

  private let lock = NSLock()
  private var replies: [Reply]
  private(set) var requests: [URLRequest] = []
  private(set) var waits: [TimeInterval] = []

  init(_ replies: Reply...) { self.replies = replies }

  func client(_ configuration: Configuration = Configuration()) -> ReadwiseClient {
    var client = ReadwiseClient(token: "secret", configuration: configuration)
    client.http.transport = { [self] request in
      let reply = lock.withLock {
        requests.append(request)
        return replies.isEmpty ? Reply() : replies.removeFirst()
      }
      if let error = reply.error { throw error }
      let response = HTTPURLResponse(
        url: request.url!, statusCode: reply.status, httpVersion: nil,
        headerFields: reply.headers)!
      return (Data(reply.body.utf8), response)
    }
    client.http.sleep = { [self] seconds in lock.withLock { waits.append(seconds) } }
    return client
  }
}
