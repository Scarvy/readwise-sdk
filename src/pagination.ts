/**
 * A list that loads its pages as you read them. Nothing is requested until you
 * iterate it or call a method.
 *
 * ```ts
 * for await (const highlight of readwise.highlights.list()) { ... }
 * ```
 */
export class PagedList<T> implements AsyncIterable<T> {
  /** Reads one page at a time. */
  readonly pages: () => AsyncGenerator<T[], void, undefined>;

  /** @internal */
  constructor(pages: () => AsyncGenerator<T[], void, undefined>) {
    this.pages = pages;
  }

  async *[Symbol.asyncIterator](): AsyncGenerator<T, void, undefined> {
    for await (const page of this.pages()) yield* page;
  }

  /** Loads every page. On a large library this can wait on rate limits. */
  async all(): Promise<T[]> {
    const items: T[] = [];
    for await (const item of this) items.push(item);
    return items;
  }

  /** Loads only the first page. */
  async firstPage(): Promise<T[]> {
    const { value } = await this.pages().next();
    return value ?? [];
  }
}

/** Readwise v2 lists: `page=2` while there is a `next` URL. */
export function byPageNumber<T>(
  load: (page: number) => Promise<{ results: T[]; next: string | null }>,
  firstPage = 1,
): PagedList<T> {
  return new PagedList(async function* () {
    for (let page = firstPage; ; page++) {
      const { results, next } = await load(page);
      yield results;
      if (!next) return;
    }
  });
}

/** Export and Reader v3 lists: `pageCursor` from `nextPageCursor`. */
export function byPageCursor<T, C extends string | number>(
  load: (
    cursor: C | undefined,
  ) => Promise<{ results: T[]; nextPageCursor: C | null }>,
  firstCursor?: C,
): PagedList<T> {
  return new PagedList(async function* () {
    let cursor = firstCursor;
    do {
      const { results, nextPageCursor } = await load(cursor);
      yield results;
      cursor = nextPageCursor ?? undefined;
    } while (cursor);
  });
}

/**
 * Books API lists. Only the cursor is taken from the `next` URL, so the
 * credential is never sent to a URL that came from a response.
 */
export function byNextUrl<T>(
  load: (
    cursor: string | undefined,
  ) => Promise<{ results: T[]; next: string | null }>,
  firstCursor?: string,
): PagedList<T> {
  return byPageCursor(async (cursor) => {
    const { results, next } = await load(cursor);
    return {
      results,
      nextPageCursor: next && new URL(next).searchParams.get("cursor"),
    };
  }, firstCursor);
}
