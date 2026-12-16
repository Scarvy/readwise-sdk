import Foundation
import Testing

@testable import Readwise

@Suite struct WebhookTests {
  @Test(arguments: ["HighlightWebhook", "ReaderDocumentWebhook"], [false, true])
  func readsWebhooks(schema: String, minimal: Bool) throws {
    let sample = try Spec().sample(["$ref": "#/components/schemas/\(schema)"], minimal: minimal)
    let payload = try JSONSerialization.data(withJSONObject: sample)
    switch try WebhookEvent(payload: payload, secret: "text") {
    case .highlight: #expect(schema == "HighlightWebhook")
    case .document: #expect(schema == "ReaderDocumentWebhook")
    }
    for wrong in ["", "tex", "texts", "TEXT"] {
      #expect(throws: ReadwiseError.self) { try WebhookEvent(payload: payload, secret: wrong) }
    }
  }
}
