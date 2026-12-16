import Foundation

/// An error from this package.
///
/// ```swift
/// do {
///   let review = try await readwise.highlights.dailyReview.get()
/// } catch ReadwiseError.api(let error) where error.status == 404 {
///   print("There is no review today.")
/// }
/// ```
public enum ReadwiseError: Error {
  /// Readwise returned an error.
  case api(APIError)
  /// You are still over the rate limit. Wait `retryAfter` seconds before you try again.
  case rateLimited(retryAfter: TimeInterval)
  /// There was no response, because of a network problem or a timeout.
  case connection(any Error)
  /// The response was not in the expected format.
  case invalidResponse(any Error)
  /// Readwise did not accept a file.
  case uploadFailed(String)
  /// The secret in a webhook request is wrong.
  case webhookSecretMismatch
}

extension ReadwiseError: LocalizedError {
  public var errorDescription: String? {
    switch self {
    case .api(let error):
      "Readwise returned \(error.status)" + (error.message.map { ": \($0)" } ?? "")
    case .rateLimited(let retryAfter):
      "Readwise is limiting your requests. Try again in \(Int(retryAfter)) seconds."
    case .connection(let error): "Could not reach Readwise: \(error.localizedDescription)"
    case .invalidResponse(let error): "Could not read the response from Readwise: \(error)"
    case .uploadFailed(let reason): "The upload failed: \(reason)"
    case .webhookSecretMismatch: "The webhook secret does not match."
    }
  }
}

/// The details of an error that Readwise returned.
public struct APIError: Sendable {
  /// The HTTP status code.
  public let status: Int
  /// The reason for the error, if Readwise gave one.
  public let message: String?
  /// The type of error. Only the Books API sets this.
  public let code: BooksErrorCode?
  /// The fields that caused the error. Only the Books API sets this.
  public let details: [BooksErrorDetail]
  /// The response body.
  public let body: Data

  init(status: Int, body: Data) {
    struct Books: Decodable { let error: BooksError }
    struct Other: Decodable { let detail: String }

    let books = try? JSONDecoder.readwise.decode(Books.self, from: body).error
    let detail = try? JSONDecoder.readwise.decode(Other.self, from: body).detail
    // Validation errors from Highlights and Reader have a message for each field.
    let isJSON = (try? JSONSerialization.jsonObject(with: body)) != nil
    self.status = status
    self.message =
      books?.message ?? detail ?? (isJSON ? String(decoding: body, as: UTF8.self) : nil)
    self.code = books?.code
    self.details = books?.details ?? []
    self.body = body
  }
}
