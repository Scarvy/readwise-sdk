import Foundation

extension JSONDecoder {
  static var readwise: JSONDecoder {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { decoder in
      let container = try decoder.singleValueContainer()
      let text = try container.decode(String.self)
      guard let date = parseDate(text) else {
        throw DecodingError.dataCorruptedError(
          in: container, debugDescription: "Not a date: \(text)")
      }
      return date
    }
    return decoder
  }
}

extension JSONEncoder {
  static var readwise: JSONEncoder {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .custom { date, encoder in
      var container = encoder.singleValueContainer()
      try container.encode(date.readwiseText)
    }
    return encoder
  }
}

extension Date {
  /// The date as `2026-01-31T12:00:00.000Z`.
  var readwiseText: String {
    formatted(
      .iso8601.year().month().day().time(includingFractionalSeconds: true).timeZone(
        separator: .omitted))
  }
}

/// Readwise returns dates with no fraction of a second, or with up to six digits of one.
func parseDate(_ text: String) -> Date? {
  let fraction = text.firstRange(of: /\.\d+/)
  var whole = text
  if let fraction { whole.removeSubrange(fraction) }
  guard let date = try? Date(whole, strategy: .iso8601) else { return nil }
  return date + (fraction.flatMap { Double("0" + text[$0]) } ?? 0)
}
