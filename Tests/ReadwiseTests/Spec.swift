import Foundation

typealias JSON = [String: Any]

/// The OpenAPI description, used to check requests and to make sample responses.
struct Spec {
  struct Operation {
    let id: String
    let method: String
    let path: String
    let definition: JSON
  }

  let root: JSON
  let operations: [Operation]

  init() throws {
    let url = Bundle.module.url(forResource: "openapi", withExtension: "json")!
    root = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! JSON
    operations = (root["paths"] as! [String: JSON]).flatMap { path, methods in
      methods.map { method, definition in
        let definition = definition as! JSON
        return Operation(
          id: definition["operationId"] as! String, method: method.uppercased(), path: path,
          definition: definition)
      }
    }
  }

  func operation(for request: URLRequest) -> Operation? {
    let path = URLComponents(url: request.url!, resolvingAgainstBaseURL: false)!.percentEncodedPath
    return operations.first {
      let pattern = $0.path.replacing(/\{\w+\}/, with: "[^/]+")
      return $0.method == request.httpMethod
        && path.range(of: "^\(pattern)$", options: .regularExpression) != nil
    }
  }

  /// The ways a request breaks the spec.
  func problems(with request: URLRequest, for operation: Operation) -> [String] {
    var problems: [String] = []
    let items =
      URLComponents(url: request.url!, resolvingAgainstBaseURL: false)!.queryItems ?? []
    let parameters = (operation.definition["parameters"] as? [JSON] ?? [])
      .filter { $0["in"] as? String == "query" }
    for item in items {
      guard let parameter = parameters.first(where: { $0["name"] as? String == item.name }) else {
        problems.append("unknown query parameter \(item.name)")
        continue
      }
      let schema = parameter["schema"] as! JSON
      let isList = schema["type"] as? String == "array"
      let values =
        isList && item.name != "tag"
        ? item.value!.split(separator: ",").map(String.init) : [item.value!]
      for value in values {
        let schema = isList ? schema["items"] as! JSON : schema
        problems += check(parse(value, as: schema), schema, at: item.name)
      }
    }
    for parameter in parameters where parameter["required"] as? Bool == true {
      let name = parameter["name"] as! String
      if !items.contains(where: { $0.name == name }) { problems.append("missing \(name)") }
    }
    let body = request.httpBody.map { try! JSONSerialization.jsonObject(with: $0) }
    if let schema = jsonSchema(operation.definition["requestBody"]) {
      problems += check(body ?? NSNull(), schema, at: "body")
    } else if body != nil {
      problems.append("unexpected body")
    }
    return problems
  }

  /// Query values are text, so read them as the type that the spec expects.
  private func parse(_ value: String, as schema: JSON) -> Any {
    switch schema["type"] as? String {
    case "integer": Int(value) ?? value
    case "boolean": Bool(value) ?? value
    default: value
    }
  }

  private func check(_ value: Any, _ schema: JSON, at path: String) -> [String] {
    let schema = resolve(schema)
    if let options = schema["oneOf"] as? [JSON] {
      let results = options.map { check(value, $0, at: path) }
      return results.contains { $0.isEmpty } ? [] : results.flatMap { $0 }
    }
    if let allowed = schema["enum"] as? [AnyHashable], !allowed.contains(value as! AnyHashable) {
      return ["\(path): \(value) is not allowed"]
    }
    let types = types(of: schema)
    switch value {
    case is NSNull: return types.contains("null") ? [] : ["\(path): unexpected null"]
    case let value as String:
      guard types.contains("string") else { return ["\(path): unexpected text \(value)"] }
      if schema["format"] as? String == "date-time",
        value.wholeMatch(of: /\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d+)?Z/) == nil
      {
        return ["\(path): \(value) is not a date"]
      }
      return []
    case let value as [Any]:
      guard types.contains("array") else { return ["\(path): unexpected array"] }
      return value.enumerated().flatMap {
        check($1, schema["items"] as! JSON, at: "\(path)[\($0)]")
      }
    case let value as JSON:
      guard types.contains("object") else { return ["\(path): unexpected object"] }
      let properties = schema["properties"] as? [String: JSON] ?? [:]
      let missing = (schema["required"] as? [String] ?? []).filter { value[$0] == nil }
      return missing.map { "\(path): missing \($0)" }
        + value.flatMap { key, value in
          properties[key].map { check(value, $0, at: "\(path).\(key)") }
            ?? ["\(path): unknown field \(key)"]
        }
    case let value as NSNumber:
      let isBool = CFGetTypeID(value) == CFBooleanGetTypeID()
      let expected = isBool ? ["boolean"] : ["integer", "number"]
      return types.contains(where: expected.contains) ? [] : ["\(path): unexpected \(value)"]
    default: return ["\(path): unexpected \(value)"]
    }
  }

  /// A response to an operation, with its status.
  ///
  /// - Parameter minimal: Leaves out every optional field, and uses null where it is allowed.
  func sampleResponse(for operation: Operation, minimal: Bool) -> (status: Int, body: Data) {
    let responses = operation.definition["responses"] as! [String: JSON]
    let status = responses.keys.filter { $0.hasPrefix("2") }.min()!
    let body = jsonSchema(responses[status]).map { sample($0, minimal: minimal) }
    return (Int(status)!, body.map { try! JSONSerialization.data(withJSONObject: $0) } ?? Data())
  }

  func sample(_ schema: JSON, minimal: Bool) -> Any {
    let schema = resolve(schema)
    if let options = schema["oneOf"] as? [JSON] {
      let isNull = { (option: JSON) in option["type"] as? String == "null" }
      return sample(options.first { isNull($0) == minimal } ?? options[0], minimal: minimal)
    }
    let types = types(of: schema)
    if minimal, types.contains("null") { return NSNull() }
    if let allowed = schema["enum"] as? [Any] { return minimal ? allowed.last! : allowed[0] }
    switch types.first {
    case "string":
      return switch schema["format"] as? String {
      case "date-time": minimal ? "2026-01-31T12:00:00Z" : "2026-01-31T12:00:00.123456+00:00"
      case "date": "2026-01-31"
      case "uri": "https://readwise.io/next?page=2&cursor=abc"
      default: "text"
      }
    case "integer": return 7
    case "number": return 0.5
    case "boolean": return true
    case "array": return [sample(schema["items"] as! JSON, minimal: minimal)]
    default:
      let required = schema["required"] as? [String] ?? []
      if let properties = schema["properties"] as? [String: JSON] {
        return properties.filter { !minimal || required.contains($0.key) }
          .mapValues { sample($0, minimal: minimal) }
      }
      return ["key": sample(schema["additionalProperties"] as! JSON, minimal: minimal)]
    }
  }

  /// Follows references and merges `allOf`.
  func resolve(_ schema: JSON) -> JSON {
    if let reference = schema["$ref"] as? String {
      let target = reference.split(separator: "/").dropFirst()
        .reduce(root as Any) { ($0 as! JSON)[String($1)]! }
      return resolve(target as! JSON)
    }
    guard let parts = schema["allOf"] as? [JSON] else { return schema }
    var properties: JSON = [:]
    var required: [String] = []
    for part in parts.map(resolve) + [schema] {
      properties.merge(part["properties"] as? JSON ?? [:]) { $1 }
      required += part["required"] as? [String] ?? []
    }
    return ["type": "object", "properties": properties, "required": required]
  }

  private func types(of schema: JSON) -> [String] {
    if let types = schema["type"] as? [String] { return types }
    return [schema["type"] as? String ?? "object"]
  }

  private func jsonSchema(_ container: Any?) -> JSON? {
    guard let container = container as? JSON else { return nil }
    let content = resolve(container)["content"] as? [String: JSON]
    return content?["application/json"]?["schema"] as? JSON
  }
}
