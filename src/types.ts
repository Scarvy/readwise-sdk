import type { components, operations } from "./generated/schema.ts";

export type Schemas = components["schemas"];

/** Query parameters of an operation, by its `operationId` in the spec. */
export type QueryOf<K extends keyof operations> = NonNullable<
  operations[K]["parameters"]["query"]
>;
