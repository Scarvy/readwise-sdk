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
  /// Your books and reading sessions in Books (experimental).
  public var books: BooksAPI { BooksAPI(http: http) }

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

/// A client for the books and reading totals that someone has published.
///
/// It needs a public token instead of an access token, so you can ship it in an app. Create a
/// token with ``PublicTokensAPI/create(name:)``.
public struct ReadwisePublicFeed: Sendable {
  var http: HTTPClient
  let profileID: Int

  /// - Parameters:
  ///   - publicToken: A public token.
  ///   - profileID: The `profileID` that Readwise returned with the token.
  public init(
    publicToken: String, profileID: Int, configuration: Configuration = Configuration()
  ) {
    http = HTTPClient(header: ("Books-Public-Token", publicToken), configuration: configuration)
    self.profileID = profileID
  }

  /// Lists the published books, with optional filters.
  public func books(
    status: BookStatus? = nil,
    year: Int? = nil,
    order: PublicBookOrder? = nil,
    pageSize: Int? = nil
  ) -> PagedList<PublicBook> {
    http.list(
      "/books/api/v1/public/\(profileID)/books", cursor: "cursor",
      query: [
        "status": status?.rawValue, "year": year?.description, "order": order?.rawValue,
        "limit": pageSize?.description,
      ])
  }

  /// Gets the published reading totals for a year.
  ///
  /// - Parameter year: Leave this out to get the totals for all time.
  public func stats(year: Int? = nil) async throws -> PublicStats {
    try await http.request(
      .get, "/books/api/v1/public/\(profileID)/stats", query: ["year": year?.description])
  }
}
