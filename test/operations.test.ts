import assert from "node:assert/strict";
import { test } from "node:test";
import { Readwise, ReadwisePublicFeed } from "../src/index.ts";
import { operationIds, startMockServer } from "./mock-server.ts";

test("every operation in the spec is covered by a valid request", async (t) => {
  const server = await startMockServer();
  t.after(server.close);
  const { baseUrl } = server;
  const readwise = new Readwise({ token: "test", baseUrl });
  const feed = new ReadwisePublicFeed({
    publicToken: "public",
    profileId: 7,
    baseUrl,
  });
  const time = "2026-09-10T20:14:05Z";

  await readwise.checkAuth();

  const { highlights, reader, books } = readwise;
  await highlights.create({ text: "a", title: "b", highlighted_at: time });
  await highlights.list({ page_size: 10, updated__gt: time }).all();
  await highlights
    .export({ updatedAfter: time, ids: [1, 2], includeDeleted: true })
    .all();
  await highlights.get(1);
  await highlights.update(1, { color: "green" });
  await highlights.delete(1);
  await highlights.tags.list(1, { page_size: 5 }).all();
  await highlights.tags.create(1, "x");
  await highlights.tags.get(1, 2);
  await highlights.tags.update(1, 2, "y");
  await highlights.tags.delete(1, 2);
  await highlights.library.list({ category: "articles" }).all();
  await highlights.library.get(1);
  await highlights.library.update(1, {
    title_override: "x",
    cover_image: null,
  });
  await highlights.library.tags.list(1);
  await highlights.library.tags.create(1, "x");
  await highlights.library.tags.get(1, 2);
  await highlights.library.tags.update(1, 2, "y");
  await highlights.library.tags.delete(1, 2);

  await readwise.highlights.dailyReview.get();
  await readwise.highlights.dailyReview.complete();

  await reader.save({ url: "https://example.com", should_clean_html: true });
  await reader.highlight({ parent_id: "a", content: "b" });
  await reader
    .list({ location: "later", tag: ["a", "b"], withHtmlContent: true })
    .all();
  await reader.get("abc", { withRawSourceUrl: true });
  await reader.update("abc", { seen: true, reading_progress: 0.5 });
  await reader.bulkUpdate([{ id: "abc", location: "archive" }]);
  await reader.delete("abc");
  await reader.listTags().all();

  await books
    .list({ ids: [1, 2], isbns: ["9780141439549"], order: "updated" })
    .all();
  await books.create([{ product: { isbn: "9780141439549" }, rating: 4.5 }]);
  await books.update([{ id: 1, rating: null, status: "paused" }]);
  await books.delete([1, 2]);
  await books.lists.list();
  await books.lists.create({ name: "Beach reads" });
  await books.lists.update("a", { description: "" });
  await books.lists.delete("a");
  await books.lists.addBooks("a", [1]);
  await books.lists.removeBooks("a", [1, 2]);
  await books.uploads.create([{ file_name: "a.epub", size: 3 }]);
  await books.uploads.complete([{ id: 1, status: "finished" }]);
  await books.uploads.list({ upload_status: "ready" }).all();
  await books.sessions.list({ book_ids: [1, 2], include_deleted: true }).all();
  await books.sessions.create([
    {
      book_id: 1,
      started_at: time,
      ended_at: "2026-09-10T20:58:35Z",
      format: "ebook",
      percent_at_start: 0.4,
      percent_at_end: 0.5,
    },
  ]);
  await books.sessions.update([{ id: 1, caption: null }]);
  await books.sessions.delete([1]);
  await books.stats.byDay({ from: "2026-01-01", to: "2026-12-31" });
  await books.stats.summary();
  await books.stats.summary(2026);
  await books.publicTokens.create({ name: "My site" });
  await books.publicTokens.list().all();
  await books.publicTokens.revoke(1);
  await feed.books({ status: "finished", year: 2026 }).all();
  await feed.stats(2026);

  for (const { method, url, problems } of server.requests)
    assert.deepEqual(problems, [], `${method} ${url.pathname}${url.search}`);
  const covered = new Set(server.requests.map((x) => x.operation));
  assert.deepEqual(
    operationIds.filter((id) => !covered.has(id)),
    [],
  );

  for (const { url, headers } of server.requests) {
    const isPublic = url.pathname.includes("/public/");
    assert.equal(headers.authorization, isPublic ? undefined : "Token test");
    assert.equal(
      headers["books-public-token"],
      isPublic ? "public" : undefined,
    );
  }
});
