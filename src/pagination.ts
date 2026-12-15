interface Page<T, C> {
  items: T[];
  /** Where the next page starts, or undefined on the last page. */
  next: C | undefined;
}

/**
 * A list that loads its pages as you read them. Nothing is requested until you
 * iterate it or call a method.
 *
 * ```ts
 * for await (const highlight of readwise.highlights.list()) { ... }
 * ```
 */
export class PagedList<T> implements AsyncIterable<T> {
  readonly #pages: () => AsyncGenerator<T[], void, undefined>;

  private constructor(pages: () => AsyncGenerator<T[], void, undefined>) {
    this.#pages = pages;
  }

  /** @internal */
  static from<T, C>(
    load: (cursor: C | undefined) => Promise<Page<T, C>>,
  ): PagedList<T> {
    return new PagedList<T>(async function* () {
      let cursor: C | undefined;
      do {
        const page = await load(cursor);
        yield page.items;
        cursor = page.next;
      } while (cursor !== undefined);
    });
  }

  /** Reads one page at a time. */
  pages(): AsyncGenerator<T[], void, undefined> {
    return this.#pages();
  }

  async *[Symbol.asyncIterator](): AsyncGenerator<T, void, undefined> {
    for await (const page of this.#pages()) yield* page;
  }

  /** Loads every page. On a large library this can wait on rate limits. */
  async all(): Promise<T[]> {
    const items: T[] = [];
    for await (const page of this.#pages()) for (const x of page) items.push(x);
    return items;
  }

  /** Loads only the first page. */
  async firstPage(): Promise<T[]> {
    for await (const page of this.#pages()) return page;
    return [];
  }
}

/** Readwise v2 lists: `page=2` while there is a `next` URL. */
export function byPageNumber<T>(
  load: (page: number) => Promise<{ results: T[]; next: string | null }>,
  firstPage = 1,
): PagedList<T> {
  return PagedList.from<T, number>(async (page = firstPage) => {
    const { results, next } = await load(page);
    return { items: results, next: next ? page + 1 : undefined };
  });
}

/** Export and Reader v3 lists: `pageCursor` from `nextPageCursor`. */
export function byPageCursor<T, C extends string | number>(
  load: (
    pageCursor: C | undefined,
  ) => Promise<{ results: T[]; nextPageCursor: C | null }>,
  firstCursor?: C,
): PagedList<T> {
  return PagedList.from<T, C>(async (cursor = firstCursor) => {
    const { results, nextPageCursor } = await load(cursor);
    return { items: results, next: nextPageCursor ?? undefined };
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
  return PagedList.from<T, string>(async (cursor = firstCursor) => {
    const { results, next } = await load(cursor);
    const nextCursor = next && new URL(next).searchParams.get("cursor");
    return { items: results, next: nextCursor || undefined };
  });
}
