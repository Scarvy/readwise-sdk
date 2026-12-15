# readwise-sdk

A TypeScript and JavaScript SDK for [Readwise](https://readwise.io). It supports all three Readwise products: Highlights, Reader and Books.

This is an unofficial project. Readwise does not make or support it.

- Supports every endpoint in the [Highlights](https://readwise.io/api_deets), [Reader](https://readwise.io/reader_api) and [Books](https://readwise.io/books_api) API docs
- Includes types for every request and response
- Loads long lists page by page
- Waits and tries again when you reach a rate limit
- Has no dependencies

## Installation

```bash
npm install readwise-sdk
```

You need Node.js 20.19 or later.

## Quick start

1. Get your access token from [readwise.io/access_token](https://readwise.io/access_token).
2. Create a client and save a highlight:

```ts
import { Readwise } from "readwise-sdk";

const readwise = new Readwise({ token: "YOUR_TOKEN" });

await readwise.highlights.create({
  text: "Call me Ishmael.",
  title: "Moby Dick",
  author: "Herman Melville",
});
```

You can also set the `READWISE_TOKEN` environment variable and call `new Readwise()` without a token.

Your access token gives full access to your account. Don't put it in a web page or commit it to Git.

## Examples

### Export your highlights

```ts
const books = await readwise.highlights.export().all();

for (const book of books) {
  console.log(book.title, book.highlights.length);
}
```

To get only what has changed since your last export, pass a date:

```ts
const changes = await readwise.highlights
  .export({ updatedAfter: "2026-01-01T00:00:00Z" })
  .all();
```

### Save an article to Reader

```ts
const article = await readwise.reader.save({
  url: "https://example.com/article",
  tags: ["to-read"],
});
```

### Highlight a passage in Reader

```ts
await readwise.reader.highlight({
  parent_id: article.id,
  content: "The exact text of the passage",
  notes: "Why this matters",
});
```

### Find the books you are reading

```ts
const currentBooks = await readwise.books
  .list({ status: "currently_reading" })
  .all();
```

## Methods

Your editor shows a description of each method and its options.

| Property                          | Methods                                                                          |
| --------------------------------- | -------------------------------------------------------------------------------- |
| `readwise`                        | `checkAuth`                                                                      |
| `readwise.highlights`             | `create`, `list`, `export`, `get`, `update`, `delete`                            |
| `readwise.highlights.tags`        | `list`, `create`, `get`, `update`, `delete`                                      |
| `readwise.highlights.books`       | `list`, `get`, `update`                                                          |
| `readwise.highlights.books.tags`  | `list`, `create`, `get`, `update`, `delete`                                      |
| `readwise.highlights.dailyReview` | `get`, `complete`                                                                |
| `readwise.reader`                 | `save`, `highlight`, `list`, `get`, `update`, `bulkUpdate`, `delete`, `listTags` |
| `readwise.books`                  | `list`, `create`, `update`, `delete`                                             |
| `readwise.books.lists`            | `list`, `create`, `update`, `delete`, `addBooks`, `removeBooks`                  |
| `readwise.books.uploads`          | `upload`, `create`, `complete`, `list`                                           |
| `readwise.books.sessions`         | `list`, `create`, `update`, `delete`                                             |
| `readwise.books.stats`            | `byDay`, `summary`                                                               |
| `readwise.books.publicTokens`     | `create`, `list`, `revoke`                                                       |

There are two kinds of books:

- `readwise.highlights.books` contains the sources of your highlights, including articles and podcasts.
- `readwise.books` is your library in Books. Its API is experimental, so Readwise can change it without notice.

Field names match the Readwise API, so they use underscores, as in `source_url`.

## Working with lists

Most `list` methods, along with `export` and `listTags`, load one page at a time. You can loop over the items:

```ts
for await (const document of readwise.reader.list({ location: "later" })) {
  console.log(document.title);
}
```

You can also use one of these methods:

| Method         | Result                          |
| -------------- | ------------------------------- |
| `.all()`       | An array of every item          |
| `.firstPage()` | An array of the first page only |
| `.pages()`     | A loop over one page at a time  |

Readwise allows only 20 requests per minute for many lists. Loading a large library with `.all()` can take several minutes.

## Handling errors

When Readwise returns an error, the SDK throws a `ReadwiseAPIError`:

```ts
import { ReadwiseAPIError } from "readwise-sdk";

try {
  const review = await readwise.highlights.dailyReview.get();
  console.log(review.highlights);
} catch (error) {
  if (error instanceof ReadwiseAPIError && error.status === 404) {
    console.log("There is no review today.");
  } else {
    throw error;
  }
}
```

| Error                     | Cause                                                         |
| ------------------------- | ------------------------------------------------------------- |
| `ReadwiseAPIError`        | Readwise returned an error. Check `status` and `body`.        |
| `ReadwiseRateLimitError`  | You are still over the rate limit. Wait `retryAfter` seconds. |
| `ReadwiseConnectionError` | There was no response. Check `cause`.                         |

All of these extend `ReadwiseError`.

Some methods change several items at once. These can succeed for some items and fail for others without throwing an error. Check `success` on each result from `reader.bulkUpdate`, and `status` on each result from `readwise.books`.

## Retries and timeouts

When you reach a rate limit, the SDK waits for as long as Readwise asks and then tries again.

If the server fails or the connection drops, the SDK retries only requests that read data. It does not repeat a request that changes data, because the first one may have worked.

You can change these settings:

```ts
const patientReadwise = new Readwise({
  maxRetries: 5, // Default: 3
  maxRetryAfterSeconds: 300, // Default: 90
  timeoutMs: 30_000, // Default: 60,000
});
```

To cancel a request, pass an `AbortSignal` as the last argument:

```ts
const review = await readwise.highlights.dailyReview.get({
  signal: AbortSignal.timeout(5_000),
});
```

## Showing your books on a website

A public token lets a web page read the books you publish, without access to the rest of your account.

Create one with your access token. This makes your books and reading totals public.

```ts
const { token, profile_id } = await readwise.books.publicTokens.create({
  name: "My website",
});
```

Then use it in your web page:

```ts
import { ReadwisePublicFeed } from "readwise-sdk";

const feed = new ReadwisePublicFeed({
  publicToken: "YOUR_PUBLIC_TOKEN",
  profileId: 123,
});
const finished = await feed.books({ status: "finished" }).firstPage();
```

## Receiving webhooks

`parseWebhook` checks the secret in a webhook request and returns the event. It throws an error if the secret is wrong.

```ts
import { parseWebhook } from "readwise-sdk";

export async function POST(request: Request) {
  const event = parseWebhook(
    await request.text(),
    process.env.READWISE_WEBHOOK_SECRET!,
  );
  if (event.event_type === "readwise.highlight.created") {
    console.log(event.text);
  }
  return new Response("OK");
}
```

You can find the secret in your [webhook settings](https://readwise.io/webhook).

## Moving from readwise-reader-api

This package replaces [readwise-reader-api](https://github.com/Scarvy/readwise-reader-api).

| readwise-reader-api                                      | readwise-sdk                                                       |
| -------------------------------------------------------- | ------------------------------------------------------------------ |
| `new Readwise({ auth })`                                 | `new Readwise({ token })`                                          |
| `new Reader({ auth })`                                   | `new Readwise({ token }).reader`                                   |
| `readwise.highlights.list(filters)`                      | `readwise.highlights.list(filters).all()`                          |
| `readwise.highlights.export(filters)`                    | `readwise.highlights.export(filters).all()`                        |
| `readwise.books.list(filters)`                           | `readwise.highlights.books.list(filters).all()`                    |
| `readwise.books.details(id)`                             | `readwise.highlights.books.get(id)`                                |
| `readwise.review.daily()`                                | `readwise.highlights.dailyReview.get()`                            |
| `reader.document.create(document)`                       | `readwise.reader.save(document)`                                   |
| `reader.document.list(location, category, updatedAfter)` | `readwise.reader.list({ location, category, updatedAfter }).all()` |
| `reader.document.id(id)`                                 | `readwise.reader.get(id)`                                          |

Some fields have new names too. For example, `shouldCleanHtml` is now `should_clean_html`.

## Contributing

```bash
npm install
npm run check
```

The types come from [readwise-openapi](https://github.com/Scarvy/readwise-openapi), which describes the Readwise APIs. This repository has a copy in `spec/openapi.yaml`.

When the description changes, replace the copy and run `npm run generate`. The tests fail if the SDK is missing an endpoint or sends a request that does not match the description.

## License

[ISC](LICENSE)
