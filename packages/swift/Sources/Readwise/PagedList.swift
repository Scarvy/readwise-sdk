/// A list that loads one page at a time, as you read it.
///
/// No request is sent until you loop over the list or call one of its methods.
///
/// ```swift
/// // Read the items one by one.
/// for try await highlight in readwise.highlights.list() {
///   print(highlight.text)
/// }
///
/// // Or load them all into an array.
/// let highlights = try await readwise.highlights.list().all()
/// ```
public struct PagedList<Element: Decodable & Sendable>: AsyncSequence, Sendable {
  typealias Load = @Sendable (_ position: String?) async throws -> (items: [Element], next: String?)

  let load: Load

  /// Loads every page and returns all the items.
  ///
  /// This can take several minutes for a large library, because Readwise limits how often you
  /// can request a page.
  public func all() async throws -> [Element] {
    try await reduce(into: []) { $0.append($1) }
  }

  /// Loads the first page and returns its items.
  public func firstPage() async throws -> [Element] {
    try await load(nil).items
  }

  public func makeAsyncIterator() -> AsyncIterator { AsyncIterator(load: load) }

  public struct AsyncIterator: AsyncIteratorProtocol {
    let load: Load
    var page: ArraySlice<Element> = []
    var position: String?
    var isLastPage = false

    public mutating func next() async throws -> Element? {
      while page.isEmpty {
        guard !isLastPage else { return nil }
        let (items, next) = try await load(position)
        page = items[...]
        position = next
        isLastPage = next == nil
      }
      return page.removeFirst()
    }
  }
}
