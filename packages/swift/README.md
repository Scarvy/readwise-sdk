# Readwise for Swift

A Swift package for [Readwise](https://readwise.io). It supports all three Readwise products: Highlights, Reader and Books.

This is an unofficial project. Readwise does not make or support it.

- Supports every endpoint in the [Highlights](https://readwise.io/api_deets), [Reader](https://readwise.io/reader_api) and [Books](https://readwise.io/books_api) API docs
- Uses `async`/`await` and Swift types for every request and response
- Loads long lists page by page
- Waits and tries again when you reach a rate limit
- Has no dependencies

## Installation

Add the package to your `Package.swift`:

```swift
.package(url: "https://github.com/Scarvy/readwise-sdk", from: "0.2.0")
```

Then add `Readwise` to your target:

```swift
.product(name: "Readwise", package: "readwise-sdk")
```

In Xcode, choose **File > Add Package Dependencies** and enter the same URL.

You need Swift 6 and macOS 13, iOS 16, tvOS 16, watchOS 9 or visionOS 1, or later.

## Quick start

1. Get your access token from [readwise.io/access_token](https://readwise.io/access_token).
2. Create a client and save a highlight:

```swift
import Readwise

let readwise = ReadwiseClient(token: "YOUR_TOKEN")

try await readwise.highlights.create([
  NewHighlight(text: "Call me Ishmael.", title: "Moby Dick", author: "Herman Melville")
])
```

Your access token gives full access to your account. Don't include it in an app that you share or commit it to Git. If other people use your app, ask for their token and store it in the Keychain.

## Examples

### Export your highlights

```swift
for try await book in readwise.highlights.export() {
  print(book.title, book.highlights.count)
}
```

To get only what has changed since your last export, pass a date:

```swift
let changes = try await readwise.highlights.export(updatedAfter: lastExport).all()
```

### Save an article to Reader

```swift
let article = try await readwise.reader.save(
  NewDocument(url: "https://example.com/article", tags: ["to-read"]))
```

### Highlight a passage in Reader

```swift
try await readwise.reader.highlight(
  NewReaderHighlight(
    parentID: article.id, content: "The exact text of the passage", notes: "Why this matters"))
```

### Update a book

The Books API is experimental, so Readwise can change it without notice.

```swift
let results = try await readwise.books.update([
  BookUpdate(id: 123, status: .finished, rating: .set(4.5), review: .clear)
])
```

Fields that you leave out stay the same. Use `.clear` to remove a value.

## Working with lists

Most `list` methods, along with `export` and `listTags`, load one page at a time. You can loop over the items:

```swift
for try await document in readwise.reader.list(location: .later) {
  print(document.title ?? document.url)
}
```

You can also load every item with `.all()`, or only the first page with `.firstPage()`.

Readwise allows only 20 requests per minute for many lists. Loading a large library can take several minutes.

## Handling errors

Methods throw a `ReadwiseError`. When Readwise returns an error, you can check its status and message:

```swift
do {
  let review = try await readwise.highlights.dailyReview.get()
  print(review.highlights)
} catch ReadwiseError.api(let error) where error.status == 404 {
  print("There is no review today.")
}
```

Some methods change several items at once. These can succeed for some items and fail for others without throwing an error. Check `success` on each result from `reader.bulkUpdate`, and `status` on each result from `readwise.books`.

## Retries and timeouts

When you reach a rate limit, the client waits for as long as Readwise asks and then tries again.

If the server fails or the connection drops, the client retries only requests that read data. It does not repeat a request that changes data, because the first one may have worked.

You can change these settings:

```swift
let patientReadwise = ReadwiseClient(
  token: "YOUR_TOKEN",
  configuration: Configuration(maxRetries: 5, maxRetryAfter: 300, timeout: 30))
```

## Receiving webhooks

`WebhookEvent` checks the secret in a webhook request and reads the event. It throws an error if the secret is wrong.

```swift
switch try WebhookEvent(payload: body, secret: secret) {
case .highlight(let highlight):
  print(highlight.text)
case .document(let document):
  print(document.eventType.rawValue, document.url)
}
```

You can find the secret in your [webhook settings](https://readwise.io/webhook).

## Contributing

Install [SwiftLint](https://github.com/realm/SwiftLint) with `brew install swiftlint`. Before you open a pull request, run these at the top of the repository:

```bash
swift format --in-place --recursive packages/swift Package.swift
swiftlint
swift test
```

The types come from [readwise-openapi](https://github.com/Scarvy/readwise-openapi), which describes the Readwise APIs. This repository has a copy in [`spec/openapi.yaml`](../../spec/openapi.yaml).

When the description changes, replace the copy and run `uv run packages/swift/Scripts/generate.py`. The tests fail if the package is missing an endpoint or sends a request that does not match the description.

## License

[ISC](../../LICENSE)
