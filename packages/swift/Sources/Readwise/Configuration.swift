import Foundation

/// Settings for every request that a client makes.
public struct Configuration: Sendable {
  /// The address of the API.
  public var baseURL: URL
  /// How many times to retry a failed request.
  public var maxRetries: Int
  /// The longest time to wait when Readwise limits the request rate, in seconds.
  public var maxRetryAfter: TimeInterval
  /// How long to wait for a response, in seconds.
  public var timeout: TimeInterval

  public init(
    baseURL: URL = URL(string: "https://readwise.io")!,
    maxRetries: Int = 3,
    maxRetryAfter: TimeInterval = 90,
    timeout: TimeInterval = 60
  ) {
    self.baseURL = baseURL
    self.maxRetries = maxRetries
    self.maxRetryAfter = maxRetryAfter
    self.timeout = timeout
  }
}
