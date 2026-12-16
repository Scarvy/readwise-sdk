import { readFileSync } from "node:fs";
import { createServer, type IncomingHttpHeaders } from "node:http";
import type { AddressInfo } from "node:net";
import { Ajv2020 } from "ajv/dist/2020.js";
import addFormats from "ajv-formats";
import { parse } from "yaml";

const spec = parse(
  readFileSync(new URL("../../../spec/openapi.yaml", import.meta.url), "utf8"),
);
const ajv = new Ajv2020({ strict: false, coerceTypes: true });
addFormats.default(ajv);
ajv.addSchema({ $id: "spec", components: spec.components });

/** Points `#/components` references at the registered spec. */
const compile = (schema: object) =>
  ajv.compile(
    JSON.parse(JSON.stringify(schema).replaceAll('"#/', '"spec#/')) as object,
  );

interface Operation {
  id: string;
  method: string;
  pattern: RegExp;
  parameters: { name: string; in: string; required?: boolean; schema: any }[];
  bodySchema?: object;
}

const operations: Operation[] = Object.entries<any>(spec.paths).flatMap(
  ([path, methods]) =>
    Object.entries<any>(methods).map(([method, op]) => ({
      id: op.operationId,
      method: method.toUpperCase(),
      pattern: new RegExp(`^${path.replace(/\{\w+\}/g, "[^/]+")}$`),
      parameters: op.parameters ?? [],
      bodySchema: op.requestBody?.content["application/json"].schema,
    })),
);
export const operationIds = operations.map((op) => op.id);

export interface RecordedRequest {
  operation: string | undefined;
  method: string;
  url: URL;
  headers: IncomingHttpHeaders;
  text: string;
  body: any;
  /** Ways the request breaks the spec. */
  problems: string[];
}

export interface Reply {
  status?: number;
  headers?: Record<string, string>;
  body?: unknown;
  /** Drops the connection instead of answering. */
  drop?: boolean;
  /** Never answers. */
  hang?: boolean;
}

function checkAgainstSpec(method: string, url: URL, body: unknown) {
  const operation = operations.find(
    (op) => op.method === method && op.pattern.test(url.pathname),
  );
  if (!operation)
    return { problems: [`not in the spec: ${method} ${url.pathname}`] };
  const problems: string[] = [];
  const query = operation.parameters.filter((p) => p.in === "query");
  for (const name of new Set(url.searchParams.keys())) {
    const parameter = query.find((p) => p.name === name);
    if (!parameter) {
      problems.push(`unknown query parameter ${name}`);
      continue;
    }
    const values = url.searchParams.getAll(name);
    const isArray = parameter.schema.type === "array";
    const value = {
      value: isArray
        ? name === "tag"
          ? values
          : values[0]!.split(",")
        : values[0],
    };
    const validate = compile({ properties: { value: parameter.schema } });
    if (!validate(value))
      problems.push(`${name}: ${ajv.errorsText(validate.errors)}`);
  }
  for (const p of query)
    if (p.required && !url.searchParams.has(p.name))
      problems.push(`missing query parameter ${p.name}`);
  if (operation.bodySchema) {
    const validate = compile(operation.bodySchema);
    if (!validate(structuredClone(body)))
      problems.push(`body: ${ajv.errorsText(validate.errors)}`);
  } else if (body !== undefined) problems.push("unexpected body");
  return { operation: operation.id, problems };
}

/** A local stand-in for Readwise that checks every request against the spec. */
export async function startMockServer() {
  const requests: RecordedRequest[] = [];
  const replies: Reply[] = [];
  const server = createServer(async (req, res) => {
    let text = "";
    for await (const chunk of req) text += chunk;
    const url = new URL(req.url!, "http://mock");
    const isJson = req.headers["content-type"] === "application/json";
    const body = isJson && text ? JSON.parse(text) : undefined;
    const method = req.method!;
    requests.push({
      method,
      url,
      headers: req.headers,
      text,
      body,
      operation: undefined,
      ...checkAgainstSpec(method, url, body),
    });
    const reply = replies.shift() ?? {
      body: { results: [], next: null, nextPageCursor: null },
    };
    if (reply.hang) return;
    if (reply.drop) return void req.socket.destroy();
    res.writeHead(reply.status ?? 200, {
      "Content-Type": "application/json",
      ...reply.headers,
    });
    res.end(
      reply.body === undefined
        ? undefined
        : typeof reply.body === "string"
          ? reply.body
          : JSON.stringify(reply.body),
    );
  });
  await new Promise<void>((resolve) =>
    server.listen(0, "127.0.0.1", () => resolve()),
  );
  return {
    baseUrl: `http://127.0.0.1:${(server.address() as AddressInfo).port}`,
    requests,
    /** Queues answers, used in order. After that, lists are empty. */
    reply: (...next: Reply[]) => void replies.push(...next),
    close: () => {
      server.closeAllConnections();
      server.close();
    },
  };
}
