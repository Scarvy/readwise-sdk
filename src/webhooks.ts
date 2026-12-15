import { ReadwiseError } from "./errors.ts";
import type { Schemas } from "./types.ts";

/** An event that Readwise sends to your webhook. Check `event_type` to see which one. */
export type WebhookEvent =
  Schemas["HighlightWebhook"] | Schemas["ReaderDocumentWebhook"];

/**
 * Checks that a webhook request came from Readwise, and returns the event.
 *
 * Readwise includes your webhook's secret in the request body. This function compares
 * it with the secret that you pass in.
 *
 * @param payload - The request body, as text or as parsed JSON.
 * @param secret - The secret from your webhook settings.
 * @throws {@link ReadwiseError} if the secret does not match.
 *
 * @example
 * ```ts
 * const event = parseWebhook(body, process.env.READWISE_WEBHOOK_SECRET!);
 * if (event.event_type === "readwise.highlight.created") {
 *   console.log(event.text);
 * }
 * ```
 */
export function parseWebhook(
  payload: string | object,
  secret: string,
): WebhookEvent {
  const event: WebhookEvent =
    typeof payload === "string" ? JSON.parse(payload) : payload;
  // An empty secret must not match a payload that also has one.
  if (!secret || !constantTimeEqual(String(event.secret), secret))
    throw new ReadwiseError("The webhook secret does not match");
  return event;
}

/** Compares every character, so the time taken does not reveal where they differ. */
function constantTimeEqual(a: string, b: string): boolean {
  let difference = a.length ^ b.length;
  for (let i = 0; i < a.length; i++)
    difference |= a.charCodeAt(i) ^ b.charCodeAt(i % b.length);
  return difference === 0;
}
