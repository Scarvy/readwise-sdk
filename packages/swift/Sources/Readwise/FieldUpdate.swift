/// A change to a field that can be empty.
///
/// Leave the field out to keep its value.
///
/// ```swift
/// BookUpdate(id: 123, rating: .set(4.5), review: .clear)
/// ```
public enum FieldUpdate<Value> {
  /// Replaces the value.
  case set(Value)
  /// Removes the value.
  case clear
}

extension FieldUpdate: Equatable where Value: Equatable {}
extension FieldUpdate: Hashable where Value: Hashable {}
extension FieldUpdate: Sendable where Value: Sendable {}

extension FieldUpdate: Encodable where Value: Encodable {
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    switch self {
    case .set(let value): try container.encode(value)
    case .clear: try container.encodeNil()
    }
  }
}
