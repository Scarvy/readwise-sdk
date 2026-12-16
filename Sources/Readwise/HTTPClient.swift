import Foundation

/// Sends requests and retries them when it is safe to do so.
struct HTTPClient: Sendable {
  enum Method: String {
    case get = "GET"
    case post = "POST"
    case patch = "PATCH"
    case delete = "DELETE"
  }

  let header: (name: String, value: String)
  let configuration: Configuration
  /// Tests replace these to avoid the network and the waiting.
  var transport: @Sendable (URLRequest) async throws -> (Data, HTTPURLResponse) = {
    let (data, response) = try await session.data(for: $0)
    // The response to an HTTP request always has this type.
    // swiftlint:disable:next force_cast
    return (data, response as! HTTPURLResponse)
  }
  var sleep: @Sendable (TimeInterval) async throws -> Void = {
    try await Task.sleep(for: .seconds($0))
  }

  static let session = URLSession(configuration: .ephemeral)

  init(header: (String, String), configuration: Configuration) {
    self.header = header
    self.configuration = configuration
  }

  /// Sends a request and decodes the response.
  func request<Response: Decodable>(
    _ method: Method, _ path: String, query: [String: String?] = [:],
    body: (any Encodable)? = nil
  ) async throws -> Response {
    let (data, _) = try await send(method, path, query: query.asItems, body: body)
    return try decode(data)
  }

  /// Sends a request and returns the `results` of the response.
  func results<Element: Decodable>(
    _ method: Method, _ path: String, query: [String: String?] = [:],
    body: (any Encodable)? = nil
  ) async throws -> [Element] {
    let response: Page<Element> = try await request(method, path, query: query, body: body)
    return response.results
  }

  /// Sends a request and returns the response body and status.
  @discardableResult
  func send(
    _ method: Method, _ path: String, query: [(String, String)] = [],
    body: (any Encodable)? = nil
  ) async throws -> (data: Data, status: Int) {
    var address = configuration.baseURL.absoluteString + path
    if !query.isEmpty {
      address += "?" + query.map { "\($0)=\(percentEncode($1))" }.joined(separator: "&")
    }
    var request = URLRequest(
      url: URL(string: address)!, cachePolicy: .reloadIgnoringLocalCacheData,
      timeoutInterval: configuration.timeout)
    request.httpMethod = method.rawValue
    request.httpShouldHandleCookies = false
    request.setValue(header.value, forHTTPHeaderField: header.name)
    if let body {
      request.httpBody = try JSONEncoder.readwise.encode(body)
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    }
    return try await send(request, isRead: method == .get)
  }

  private func send(_ request: URLRequest, isRead: Bool) async throws -> (Data, Int) {
    // A 429 was never processed, so any method can be sent again. After other failures a
    // write may have gone through, so only reads are repeated.
    var attempt = 0
    while true {
      let canRetry = attempt < configuration.maxRetries
      let backoff = 0.5 * pow(2, Double(attempt))
      attempt += 1

      let data: Data
      let response: HTTPURLResponse
      do {
        (data, response) = try await transport(request)
      } catch {
        try Task.checkCancellation()
        guard isRead, canRetry else { throw ReadwiseError.connection(error) }
        try await sleep(backoff)
        continue
      }

      switch response.statusCode {
      case 200..<300:
        return (data, response.statusCode)
      case 429:
        let retryAfter =
          response.value(forHTTPHeaderField: "Retry-After").flatMap(TimeInterval.init) ?? 1
        guard canRetry, retryAfter <= configuration.maxRetryAfter else {
          throw ReadwiseError.rateLimited(retryAfter: retryAfter)
        }
        try await sleep(retryAfter)
      case 500... where isRead && canRetry:
        try await sleep(backoff)
      default:
        throw ReadwiseError.api(APIError(status: response.statusCode, body: data))
      }
    }
  }

  func decode<Response: Decodable>(_ data: Data) throws -> Response {
    do {
      return try JSONDecoder.readwise.decode(Response.self, from: data)
    } catch {
      throw ReadwiseError.invalidResponse(error)
    }
  }

  /// A list that loads one page at a time.
  ///
  /// - Parameter cursor: The query parameter that selects a page.
  func list<Element>(
    _ path: String, cursor: String, query: [String: String?] = [:], tags: [String] = []
  ) -> PagedList<Element> {
    PagedList { position in
      var items = query.asItems + tags.map { ("tag", $0) }
      if let position { items.append((cursor, position)) }
      let page: Page<Element> = try decode(try await send(.get, path, query: items).data)
      return (page.results, page.next(cursor: cursor))
    }
  }
}

/// A response with `results`. Lists also have one of two ways to point to the next page.
struct Page<Element: Decodable>: Decodable {
  let results: [Element]
  let next: String?
  let nextPageCursor: PageCursor?

  func next(cursor: String) -> String? {
    if let nextPageCursor { return nextPageCursor.value }
    // Take only the cursor, so your token is never sent to an address from a response.
    return next.flatMap(URLComponents.init(string:))?.queryItems?.first { $0.name == cursor }?.value
  }
}

/// A cursor, which the highlights export returns as a number and Reader returns as text.
struct PageCursor: Decodable {
  let value: String

  init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    if let number = try? container.decode(Int.self) {
      value = String(number)
    } else {
      value = try container.decode(String.self)
    }
  }
}

extension [String: String?] {
  /// The parameters that have a value, in a fixed order.
  fileprivate var asItems: [(String, String)] {
    compactMapValues { $0 }.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
  }
}

extension Sequence where Element: CustomStringConvertible {
  /// The elements as `1,2,3`.
  var commaSeparated: String { map(\.description).joined(separator: ",") }
}

/// Encodes everything that has a meaning in a URL, including `+` and `/`.
func percentEncode(_ text: String) -> String {
  let allowed = CharacterSet(
    charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
  return text.addingPercentEncoding(withAllowedCharacters: allowed)!
}
