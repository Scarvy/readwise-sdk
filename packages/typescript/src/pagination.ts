/**
 * A list that loads one page at a time, as you read it.
 *
 * No request is sent until you loop over the list or call one of its methods.
 *
 * @example
 * ```ts
 * // Read the items one by one.
 * for await (const highlight of readwise.highlights.list()) {
 *   console.log(highlight.text);
 * }
 *
 * // Or load them all into an array.
 * const highlights = await readwise.highlights.list().all();
 * ```
 */
export class PagedList<T> implements AsyncIterable<T> {
  /** Loops over the pages instead of the items. Each page is an array. */
  readonly pages: () => AsyncGenerator<T[], void, undefined>;

  /** @internal */
  constructor(pages: () => AsyncGenerator<T[], void, undefined>) {
    this.pages = pages;
  }

  async *[Symbol.asyncIterator](): AsyncGenerator<T, void, undefined> {
    for await (const page of this.pages()) yield* page;
  }

  /**
   * Loads every page and returns all the items.
   *
   * This can take several minutes for a large library, because Readwise limits how
   * often you can request a page.
   */
  async all(): Promise<T[]> {
    const items: T[] = [];
    for await (const item of this) items.push(item);
    return items;
  }

  /** Loads the first page and returns its items. */
  async firstPage(): Promise<T[]> {
    const { value } = await this.pages().next();
    return value ?? [];
  }
}

/** Pagination for Highlights lists, which use page numbers. */
export function paginateByNumber<T>(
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

/** Pagination for the highlights export and Reader lists, which return the next `pageCursor`. */
export function paginateByCursor<T, C extends string | number>(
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
 * Pagination for the Books API, which returns the URL of the next page.
 *
 * This takes only the cursor from the URL, so your token is never sent to an address
 * that came from a response.
 */
export function paginateByNextUrl<T>(
  load: (
    cursor: string | undefined,
  ) => Promise<{ results: T[]; next: string | null }>,
  firstCursor?: string,
): PagedList<T> {
  return paginateByCursor(async (cursor) => {
    const { results, next } = await load(cursor);
    return {
      results,
      nextPageCursor: next && new URL(next).searchParams.get("cursor"),
    };
  }, firstCursor);
}
