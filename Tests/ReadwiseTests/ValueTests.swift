import Foundation
import Testing

@testable import Readwise

@Suite struct ValueTests {
  @Test(arguments: [
    ("2026-01-31T12:00:00Z", 0), ("2026-01-31T12:00:00.5Z", 0.5),
    ("2026-01-31T12:00:00.123456Z", 0.123456), ("2026-01-31T13:00:00.25+01:00", 0.25),
  ])
  func readsDates(text: String, fraction: Double) throws {
    let date = try #require(parseDate(text))
    #expect(abs(date.timeIntervalSince1970 - 1_769_860_800 - fraction) < 0.000_01)
  }

  @Test func clearsFields() throws {
    let update = BookUpdate(id: 1, rating: .set(4.5), review: .clear)
    let encoder = JSONEncoder.readwise
    encoder.outputFormatting = .sortedKeys
    let json = String(decoding: try encoder.encode(update), as: UTF8.self)
    #expect(json == #"{"id":1,"rating":4.5,"review":null}"#)
  }

  @Test func keepsValuesThatAreNew() throws {
    let category = try JSONDecoder().decode(
      [ReaderCategory].self, from: Data(#"["hologram"]"#.utf8))
    #expect(category == [ReaderCategory(rawValue: "hologram")])
  }
}
