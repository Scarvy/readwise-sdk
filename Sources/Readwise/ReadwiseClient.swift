import Foundation

/// A client for the Readwise products: Highlights, Reader and Books.
///
/// ```swift
/// import Readwise
///
/// let readwise = ReadwiseClient(token: "YOUR_TOKEN")
/// let review = try await readwise.highlights.dailyReview.get()
/// ```
public struct ReadwiseClient: Sendable {
  var http: HTTPClient

  /// Creates a client with your access token.
  ///
  /// - Parameter token: Your token from https://readwise.io/access_token.
  public init(token: String, configuration: Configuration = Configuration()) {
    http = HTTPClient(header: ("Authorization", "Token \(token)"), configuration: configuration)
  }

  /// Creates a client with an OAuth access token. Readwise documents OAuth for the Books API
  /// only.
  public init(oauthToken: String, configuration: Configuration = Configuration()) {
    http = HTTPClient(
      header: ("Authorization", "Bearer \(oauthToken)"), configuration: configuration)
  }

  /// Your highlights, library and daily review.
  public var highlights: HighlightsAPI { HighlightsAPI(http: http) }
  /// Your documents in Reader.
  public var reader: ReaderAPI { ReaderAPI(http: http) }

  /// Checks whether your token is valid.
  public func checkAuth() async throws -> Bool {
    do {
      try await http.send(.get, "/api/v2/auth/")
      return true
    } catch ReadwiseError.api(let error) where error.status == 401 {
      return false
    }
  }
}
