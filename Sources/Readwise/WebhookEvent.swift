import Foundation

/// An event that Readwise sends to your webhook.
///
/// ```swift
/// switch try WebhookEvent(payload: body, secret: secret) {
/// case .highlight(let highlight): print(highlight.text)
/// case .document(let document): print(document.eventType.rawValue, document.url)
/// }
/// ```
public enum WebhookEvent: Hashable, Sendable {
  /// A highlight was created.
  case highlight(HighlightWebhook)
  /// A document in Reader was created or changed. Check `eventType` to see what happened.
  case document(ReaderDocumentWebhook)

  /// Checks that a webhook request came from Readwise, and reads the event.
  ///
  /// Readwise includes your webhook's secret in the request body. This compares it with the
  /// secret that you pass in.
  ///
  /// - Parameters:
  ///   - payload: The request body.
  ///   - secret: The secret from your webhook settings.
  /// - Throws: ``ReadwiseError/webhookSecretMismatch`` if the secret is wrong.
  public init(payload: Data, secret: String) throws {
    struct Envelope: Decodable {
      let eventType: WebhookEventType
      let secret: String

      enum CodingKeys: String, CodingKey {
        case eventType = "event_type"
        case secret
      }
    }
    let decoder = JSONDecoder.readwise
    do {
      let envelope = try decoder.decode(Envelope.self, from: payload)
      // An empty secret must not match a payload that also has one.
      guard !secret.isEmpty, isEqualInConstantTime(envelope.secret, secret) else {
        throw ReadwiseError.webhookSecretMismatch
      }
      self =
        envelope.eventType == .readwiseHighlightCreated
        ? .highlight(try decoder.decode(HighlightWebhook.self, from: payload))
        : .document(try decoder.decode(ReaderDocumentWebhook.self, from: payload))
    } catch let error as DecodingError {
      throw ReadwiseError.invalidResponse(error)
    }
  }
}

/// Compares every byte, so the time taken does not reveal where they differ.
private func isEqualInConstantTime(_ a: String, _ b: String) -> Bool {
  let (a, b) = (Array(a.utf8), Array(b.utf8))
  guard a.count == b.count else { return false }
  return zip(a, b).reduce(0) { $0 | ($1.0 ^ $1.1) } == 0
}
