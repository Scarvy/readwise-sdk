import assert from "node:assert/strict";
import { test, type TestContext } from "node:test";
import {
  parseWebhook,
  Readwise,
  ReadwiseAPIError,
  ReadwiseConnectionError,
  ReadwiseError,
  ReadwiseRateLimitError,
  type ReadwiseOptions,
} from "../src/index.ts";
import { startMockServer } from "./mock-server.ts";

async function setup(t: TestContext, options: ReadwiseOptions = {}) {
  const server = await startMockServer();
  t.after(server.close);
  const { baseUrl } = server;
  return {
    server,
    readwise: new Readwise({ token: "test", baseUrl, ...options }),
  };
}
const limited = (seconds: string) => ({
  status: 429,
  headers: { "Retry-After": seconds },
  body: { detail: "slow down" },
});

test("token comes from the option, then the environment", (t) => {
  const before = process.env.READWISE_TOKEN;
  t.after(() => {
    if (before === undefined) delete process.env.READWISE_TOKEN;
    else process.env.READWISE_TOKEN = before;
  });
  delete process.env.READWISE_TOKEN;
  assert.throws(() => new Readwise(), ReadwiseError);
  process.env.READWISE_TOKEN = "env";
  assert.ok(new Readwise());
});

test("an OAuth token is sent as Bearer, even with READWISE_TOKEN set", async (t) => {
  const { server } = await setup(t);
  process.env.READWISE_TOKEN ??= "env";
  const readwise = new Readwise({ oauthToken: "o", baseUrl: server.baseUrl });
  await readwise.books.lists.list();
  assert.equal(server.requests[0]!.headers.authorization, "Bearer o");
});

test("checkAuth is false only for a rejected token", async (t) => {
  const { server, readwise } = await setup(t);
  server.reply({ status: 204 }, { status: 401, body: {} }, { status: 403 });
  assert.equal(await readwise.checkAuth(), true);
  assert.equal(await readwise.checkAuth(), false);
  await assert.rejects(readwise.checkAuth(), ReadwiseAPIError);
});

test("create sends one highlight or many as a list", async (t) => {
  const { server, readwise } = await setup(t);
  await readwise.highlights.create({ text: "a" });
  await readwise.highlights.create([{ text: "a" }, { text: "b" }]);
  assert.deepEqual(
    server.requests.map((x) => [x.method, x.body]),
    [
      ["POST", { highlights: [{ text: "a" }] }],
      ["POST", { highlights: [{ text: "a" }, { text: "b" }] }],
    ],
  );
});

test("page-number lists follow next and keep the filters", async (t) => {
  const { server, readwise } = await setup(t);
  server.reply(
    { body: { results: [{ id: 1 }], next: "https://elsewhere/?page=2" } },
    { body: { results: [{ id: 2 }], next: null } },
  );
  const ids: number[] = [];
  for await (const h of readwise.highlights.list({ book_id: 5 }))
    ids.push(h.id);
  assert.deepEqual(ids, [1, 2]);
  assert.deepEqual(
    server.requests.map((x) => x.url.search),
    ["?book_id=5&page=1", "?book_id=5&page=2"],
  );
});

test("pageCursor lists accept integer cursors", async (t) => {
  const { server, readwise } = await setup(t);
  server.reply(
    { body: { results: [{ user_book_id: 1 }], nextPageCursor: 42 } },
    { body: { results: [{ user_book_id: 2 }], nextPageCursor: null } },
  );
  const all = await readwise.highlights.export({ ids: [1, 2] }).all();
  assert.equal(all.length, 2);
  assert.equal(server.requests[1]!.url.searchParams.get("pageCursor"), "42");
  assert.equal(server.requests[1]!.url.searchParams.get("ids"), "1,2");
});

test("Books lists take only the cursor from next", async (t) => {
  const { server, readwise } = await setup(t);
  server.reply({
    body: { results: [{ id: 1 }], next: "https://evil.test/x?cursor=a%2Bb" },
  });
  await readwise.books.list({ status: "finished" }).all();
  assert.equal(server.requests.length, 2);
  assert.equal(server.requests[1]!.url.search, "?status=finished&cursor=a%2Bb");
});

test("lists are lazy, stop early and can be read again", async (t) => {
  const { server, readwise } = await setup(t);
  const list = readwise.reader.list();
  assert.equal(server.requests.length, 0);
  const page = { body: { results: [{ id: "a" }], nextPageCursor: "x" } };
  server.reply(page, page);
  for await (const _ of list) break;
  assert.equal((await list.firstPage()).length, 1);
  assert.equal(server.requests.length, 2);
});

test("Reader tag filters repeat the parameter", async (t) => {
  const { server, readwise } = await setup(t);
  await readwise.reader.list({ tag: ["a", "b"] }).firstPage();
  await readwise.reader.list({ tag: [""] }).firstPage();
  assert.equal(server.requests[0]!.url.search, "?tag=a&tag=b");
  assert.equal(server.requests[1]!.url.search, "?tag=");
});

test("save reports whether the document is new", async (t) => {
  const { server, readwise } = await setup(t);
  const body = { id: "a", url: "u" };
  server.reply({ status: 201, body }, { status: 200, body });
  const input = { url: "https://example.com" };
  assert.deepEqual(await readwise.reader.save(input), {
    ...body,
    created: true,
  });
  assert.deepEqual(await readwise.reader.save(input), {
    ...body,
    created: false,
  });
});

test("empty ids never reach a different endpoint", async (t) => {
  const { server, readwise } = await setup(t);
  await assert.rejects(readwise.reader.get(""), TypeError);
  await assert.rejects(readwise.reader.delete(""), TypeError);
  await readwise.reader.delete("../list");
  assert.equal(server.requests.length, 1);
  assert.equal(server.requests[0]!.url.pathname, "/api/v3/delete/..%2Flist/");
});

test("a 429 waits for Retry-After, also on writes", async (t) => {
  const { server, readwise } = await setup(t);
  server.reply(limited("1"), { status: 201, body: { id: "a", url: "u" } });
  const start = performance.now();
  await readwise.reader.save({ url: "https://example.com" });
  assert.ok(performance.now() - start >= 990);
  assert.equal(server.requests.length, 2);
});

test("a 429 throws after maxRetries or for a long wait", async (t) => {
  const { server, readwise } = await setup(t, { maxRetries: 2 });
  server.reply(limited("0"), limited("0"), limited("0"));
  await assert.rejects(
    readwise.highlights.dailyReview.get(),
    ReadwiseRateLimitError,
  );
  assert.equal(server.requests.length, 3);
  server.reply(limited("3600"));
  await assert.rejects(readwise.highlights.dailyReview.get(), {
    status: 429,
    retryAfter: 3600,
  });
  assert.equal(server.requests.length, 4);
});

test("server and network failures are retried for reads only", async (t) => {
  const { server, readwise } = await setup(t);
  const ok = { body: { review_id: 1 } };
  server.reply({ status: 503, body: "<html>" }, { drop: true }, ok);
  assert.equal((await readwise.highlights.dailyReview.get()).review_id, 1);
  assert.equal(server.requests.length, 3);

  server.reply({ status: 503 }, { drop: true });
  await assert.rejects(readwise.highlights.dailyReview.complete(), {
    status: 503,
  });
  await assert.rejects(
    readwise.highlights.dailyReview.complete(),
    ReadwiseConnectionError,
  );
  assert.equal(server.requests.length, 5);
});

test("errors carry the message, code and details", async (t) => {
  const { server, readwise } = await setup(t);
  const details = [
    { location: "query", field: "order", code: "invalid_value", message: "x" },
  ];
  server.reply(
    { status: 404, body: { detail: "Review not found." } },
    { status: 400, body: { url: ["This field is required."] } },
    {
      status: 400,
      body: { error: { code: "invalid_value", message: "Bad order", details } },
    },
  );
  await assert.rejects(readwise.highlights.dailyReview.get(), {
    name: "ReadwiseAPIError",
    message: "Readwise returned 404: Review not found.",
  });
  await assert.rejects(readwise.reader.save({ url: "" }), {
    message: 'Readwise returned 400: {"url":["This field is required."]}',
  });
  await assert.rejects(readwise.books.list().all(), {
    message: "Readwise returned 400: Bad order",
    code: "invalid_value",
    details,
  });
});

test("requests time out, and a signal cancels a retry wait", async (t) => {
  const { server, readwise } = await setup(t, { timeoutMs: 50, maxRetries: 0 });
  server.reply({ hang: true });
  await assert.rejects(readwise.highlights.dailyReview.get(), {
    name: "ReadwiseConnectionError",
    message: "No response within 50 ms",
  });

  const patient = new Readwise({ token: "test", baseUrl: server.baseUrl });
  server.reply(limited("30"));
  const start = performance.now();
  await assert.rejects(
    patient.highlights.dailyReview.get({ signal: AbortSignal.timeout(100) }),
    { name: "TimeoutError" },
  );
  assert.ok(performance.now() - start < 5000);
});

test("upload sends the file without the credential", async (t) => {
  const { server, readwise } = await setup(t);
  const upload = { id: 9, upload_status: "processing" };
  server.reply(
    {
      body: {
        results: [
          {
            status: "created",
            upload: { id: 9 },
            upload_url: `${server.baseUrl}/storage`,
            upload_headers: { "Content-Type": "application/epub+zip" },
          },
        ],
      },
    },
    { status: 200 },
    { body: { results: [{ status: "processing", upload }] } },
  );
  const result = await readwise.books.uploads.upload({
    file: new Blob(["abc"]),
    file_name: "a.epub",
  });
  assert.deepEqual(result, upload);
  const [start, put, complete] = server.requests;
  assert.deepEqual(start!.body, { items: [{ file_name: "a.epub", size: 3 }] });
  assert.equal(put!.method, "PUT");
  assert.equal(put!.text, "abc");
  assert.equal(put!.headers.authorization, undefined);
  assert.equal(put!.headers["content-type"], "application/epub+zip");
  assert.deepEqual(complete!.body, { items: [{ id: 9 }] });
});

test("upload reports why an item failed", async (t) => {
  const { server, readwise } = await setup(t);
  const error = { code: "invalid_value", message: "Not an EPUB", details: [] };
  server.reply({ body: { results: [{ status: "error", error }] } });
  await assert.rejects(
    readwise.books.uploads.upload({
      file: new Blob(["a"]),
      file_name: "a.txt",
    }),
    /Not an EPUB/,
  );
});

test("parseWebhook accepts only the right secret", () => {
  const event = { event_type: "readwise.highlight.created", secret: "s3cret" };
  assert.deepEqual(parseWebhook(JSON.stringify(event), "s3cret"), event);
  assert.deepEqual(parseWebhook(event, "s3cret"), event);
  for (const secret of ["", "s3creT", "s3cre", "s3crets3cret"])
    assert.throws(() => parseWebhook(event, secret), ReadwiseError);
  assert.throws(() => parseWebhook({}, "s3cret"), ReadwiseError);
});
