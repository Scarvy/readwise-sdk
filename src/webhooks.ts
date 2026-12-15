import { ReadwiseError } from "./errors.ts";
import type { Schemas } from "./types.ts";

/** Any webhook Readwise sends. Narrow it with `event_type`. */
export type WebhookEvent =
  Schemas["HighlightWebhook"] | Schemas["ReaderDocumentWebhook"];

/**
 * Checks that a webhook came from Readwise and returns it typed. Readwise puts
 * the webhook's secret in the payload, so compare it with the one shown in your
 * webhook settings. Throws a `ReadwiseError` when they differ.
 */
export function parseWebhook(
  payload: string | object,
  secret: string,
): WebhookEvent {
  let event: Partial<WebhookEvent> | null;
  try {
    event = typeof payload === "string" ? JSON.parse(payload) : payload;
  } catch (cause) {
    throw new ReadwiseError("The webhook payload is not JSON", { cause });
  }
  if (
    !secret ||
    typeof event?.secret !== "string" ||
    !sameText(event.secret, secret)
  )
    throw new ReadwiseError("The webhook secret does not match");
  return event as WebhookEvent;
}

/** Compares without stopping at the first difference, so timing leaks less. */
function sameText(a: string, b: string): boolean {
  let difference = a.length ^ b.length;
  for (let i = 0; i < a.length; i++)
    difference |= a.charCodeAt(i) ^ b.charCodeAt(i % b.length);
  return difference === 0;
}
