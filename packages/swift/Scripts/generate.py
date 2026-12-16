# /// script
# requires-python = ">=3.11"
# dependencies = ["pyyaml"]
# ///
"""Writes the Swift models, and the JSON copy of the spec that the tests use.

Run it after you change spec/openapi.yaml:

    uv run packages/swift/Scripts/generate.py
"""

import json
import re
import subprocess
import textwrap
from pathlib import Path

import yaml

ROOT = Path(__file__).parent.parent

# The Swift name of each schema. Schemas that are not here have no Swift type.
RESPONSES = {
    "HighlightTag": "HighlightTag",
    "HighlightBookTag": "LibraryBookTag",
    "HighlightBook": "LibraryBook",
    "CreatedHighlightBook": "SavedLibraryBook",
    "Highlight": "Highlight",
    "ExportedHighlight": "ExportedHighlight",
    "ExportedBook": "ExportedBook",
    "DailyReviewHighlight": "DailyReviewHighlight",
    "DailyReview": "DailyReview",
    "CompletedDailyReview": "CompletedDailyReview",
    "SavedDocument": "SavedDocument",
    "ReaderDocumentTag": "ReaderDocumentTag",
    "ReaderDocument": "ReaderDocument",
    "BulkUpdateDocumentResult": "BulkUpdateDocumentResult",
    "ReaderTag": "ReaderTag",
    "BooksErrorDetail": "BooksErrorDetail",
    "BooksError": "BooksError",
    "Product": "Product",
    "Book": "Book",
    "CreateBookResult": "CreateBookResult",
    "UpdateBookResult": "UpdateBookResult",
    "DeleteBookResult": "DeleteBookResult",
    "BookwiseList": "BookList",
    "ListMembershipResult": "ListMembershipResult",
    "Upload": "Upload",
    "CreateUploadResult": "CreateUploadResult",
    "CompleteUploadResult": "CompleteUploadResult",
    "Device": "Device",
    "Session": "ReadingSession",
    "CreateSessionResult": "CreateSessionResult",
    "UpdateSessionResult": "UpdateSessionResult",
    "DeleteSessionResult": "DeleteSessionResult",
    "ReadingDay": "ReadingDay",
    "StatsSummary": "StatsSummary",
    "PublicToken": "PublicToken",
    "CreatedPublicToken": "CreatedPublicToken",
    "PublicProduct": "PublicProduct",
    "PublicBook": "PublicBook",
    "PublicStats": "PublicStats",
    "HighlightWebhook": "HighlightWebhook",
    "ReaderDocumentWebhook": "ReaderDocumentWebhook",
}
REQUESTS = {
    "CreateHighlight": "NewHighlight",
    "UpdateHighlightRequest": "HighlightUpdate",
    "UpdateHighlightBookRequest": "LibraryBookUpdate",
    "SaveDocumentRequest": "NewDocument",
    "SaveHighlightRequest": "NewReaderHighlight",
    "UpdateDocumentRequest": "DocumentUpdate",
    "BulkUpdateDocumentItem": "BulkDocumentUpdate",
    "ProductIdentity": "ProductIdentity",
    "CreateBookItem": "NewBook",
    "UpdateBookItem": "BookUpdate",
    "CreateUploadItem": "NewUpload",
    "CompleteUploadItem": "UploadCompletion",
    "DeviceInfo": "DeviceInfo",
    "CreateSessionItem": "NewReadingSession",
    "UpdateSessionItem": "ReadingSessionUpdate",
}
NAMES = RESPONSES | REQUESTS

# The Swift type for each field or query parameter that has a fixed set of values.
# Fields that share a type contribute their values to it.
ENUMS = {
    "CreateHighlight.category": "LibraryCategory",
    "HighlightBook.category": "LibraryCategory",
    "UpdateHighlightBookRequest.category": "LibraryCategory",
    "ExportedBook.category": "LibraryCategory",
    "highlightsListBooks.category": "LibraryCategory",
    "CreateHighlight.location_type": "HighlightLocationType",
    "UpdateHighlightRequest.color": "HighlightColor",
    "SaveDocumentRequest.location": "ReaderLocation",
    "ReaderDocumentBase.location": "ReaderLocation",
    "UpdateDocumentRequest.location": "ReaderLocation",
    "BulkUpdateDocumentItem.location": "ReaderLocation",
    "readerListDocuments.location": "ReaderLocation",
    "SaveDocumentRequest.category": "ReaderCategory",
    "ReaderDocumentBase.category": "ReaderCategory",
    "UpdateDocumentRequest.category": "ReaderCategory",
    "BulkUpdateDocumentItem.category": "ReaderCategory",
    "SaveHighlightRequest.category": "ReaderCategory",
    "readerListDocuments.category": "ReaderCategory",
    "BooksErrorDetail.location": "BooksErrorLocation",
    "BooksErrorDetail.code": "BooksErrorDetailCode",
    "BooksError.code": "BooksErrorCode",
    "Book.status": "BookStatus",
    "CreateBookItem.status": "BookStatus",
    "UpdateBookItem.status": "BookStatus",
    "CompleteUploadItem.status": "BookStatus",
    "PublicBook.status": "BookStatus",
    "booksListBooks.status": "BookStatus",
    "booksListPublicBooks.status": "BookStatus",
    "Book.creation_origin": "BookOrigin",
    "CreateBookResult.matched_by": "BookMatch",
    "CreateBookResult.status": "ItemStatus",
    "UpdateBookResult.status": "ItemStatus",
    "DeleteBookResult.status": "ItemStatus",
    "ListMembershipResult.status": "ItemStatus",
    "CreateUploadResult.status": "ItemStatus",
    "CompleteUploadResult.status": "ItemStatus",
    "CreateSessionResult.status": "ItemStatus",
    "UpdateSessionResult.status": "ItemStatus",
    "DeleteSessionResult.status": "ItemStatus",
    "Upload.upload_status": "UploadStatus",
    "booksListUploads.upload_status": "UploadStatus",
    "Session.format": "ReadingFormat",
    "CreateSessionItem.format": "ReadingFormat",
    "Session.origin": "ReadingSessionOrigin",
    "DeviceInfo.type": "DeviceType",
    "StatsSummary.period": "StatsPeriod",
    "booksGetStatsSummary.period": "StatsPeriod",
    "booksListBooks.order": "BookOrder",
    "booksListUploads.order": "UploadOrder",
    "booksListSessions.order": "ReadingSessionOrder",
    "booksListPublicTokens.order": "PublicTokenOrder",
    "booksListPublicBooks.order": "PublicBookOrder",
    "ReaderDocumentWebhook.event_type": "WebhookEventType",
    "HighlightWebhook.event_type": "WebhookEventType",
}
ENUM_DOCS = {
    "LibraryCategory": "The type of a book in your Highlights library.",
    "HighlightLocationType": "What the location of a highlight counts.",
    "HighlightColor": "The color of a highlight.",
    "ReaderLocation": "Where a document is in Reader.",
    "ReaderCategory": "The type of a document in Reader.",
    "BooksErrorLocation": "The part of the request that caused an error.",
    "BooksErrorDetailCode": "What is wrong with a field.",
    "BooksErrorCode": "The type of an error from the Books API.",
    "BookStatus": "The shelf that a book is on.",
    "BookOrigin": "How a book was added.",
    "BookMatch": "How Readwise matched a book that you added.",
    "ItemStatus": "What happened to one item in a request.",
    "UploadStatus": "The progress of an upload.",
    "ReadingFormat": "The format of a book in a reading session.",
    "ReadingSessionOrigin": "How a reading session was recorded.",
    "DeviceType": "The type of a reading device.",
    "StatsPeriod": "The period that reading totals cover.",
    "BookOrder": "The order of a list of books.",
    "UploadOrder": "The order of a list of uploads.",
    "ReadingSessionOrder": "The order of a list of reading sessions.",
    "PublicTokenOrder": "The order of a list of public tokens.",
    "PublicBookOrder": "The order of a list of published books.",
    "WebhookEventType": "The event that a webhook reports.",
}
# `.none` on an optional parameter would mean `nil`.
ENUM_CASES = {"none": "unspecified"}
SCALARS = {"string": "String", "integer": "Int", "number": "Double", "boolean": "Bool"}
ACRONYMS = {"id": "ID", "ids": "IDs", "url": "URL", "html": "HTML", "xp": "XP"}

spec = yaml.safe_load((ROOT.parent.parent / "spec/openapi.yaml").read_text())
schemas = spec["components"]["schemas"]
enum_values: dict[str, list[str]] = {}


def camel(name: str) -> str:
    first, *rest = [word for word in re.split(r"[^A-Za-z0-9]+", name) if word]
    return first[0].lower() + first[1:] + "".join(
        ACRONYMS.get(word, word[0].upper() + word[1:]) for word in rest
    )


def enum_case(value: str) -> str:
    if value in ENUM_CASES:
        return ENUM_CASES[value]
    return camel(value) + ("Descending" if value.startswith("-") else "")


def doc(text: str | None, indent: str = "") -> str:
    if not text:
        return ""
    text = text.replace("null clears it.", "Pass `.clear` to remove it.")
    lines = []
    for line in text.strip().splitlines():
        lines += textwrap.wrap(line, 88 - len(indent)) or [""]
    return "".join(f"{indent}/// {line}".rstrip() + "\n" for line in lines)


def fields(name: str) -> tuple[dict, set]:
    """The properties of a schema, as {name: (owner, schema)}, and the required ones."""
    schema, properties, required = schemas[name], {}, set()
    for part in schema.get("allOf", []):
        if "$ref" in part:
            inherited, needed = fields(part["$ref"].split("/")[-1])
            properties |= inherited
        else:
            needed = part.get("required", [])
            properties |= {k: (name, v) for k, v in part.get("properties", {}).items()}
        required |= set(needed)
    properties |= {k: (name, v) for k, v in schema.get("properties", {}).items()}
    return properties, required | set(schema.get("required", []))


def swift_type(schema: dict, key: str) -> tuple[str, bool]:
    """The Swift type of a schema, and whether it can be null."""
    if "$ref" in schema:
        return NAMES[schema["$ref"].split("/")[-1]], False
    if options := schema.get("oneOf"):
        (value,) = [o for o in options if o.get("type") != "null"]
        return swift_type(value, key)[0], True
    types = schema["type"] if isinstance(schema["type"], list) else [schema["type"]]
    nullable = "null" in types
    (kind,) = [t for t in types if t != "null"]
    if "enum" in schema:
        name = ENUMS[key]
        known = enum_values.setdefault(name, [])
        known += [v for v in schema["enum"] if v and v not in known]
        return name, nullable
    if kind == "array":
        return f"[{swift_type(schema['items'], key)[0]}]", nullable
    if kind == "object":
        return f"[String: {swift_type(schema['additionalProperties'], key)[0]}]", nullable
    if schema.get("format") == "date-time":
        return "Date", nullable
    return SCALARS[kind], nullable


def struct(schema_name: str) -> str:
    name, is_request = NAMES[schema_name], schema_name in REQUESTS
    properties, required = fields(schema_name)
    members, parameters, assignments, keys = [], [], [], []
    identifiable = False
    for key, (owner, schema) in properties.items():
        swift_name = camel(key)
        swift, nullable = swift_type(schema, f"{owner}.{key}")
        optional = key not in required
        if is_request and nullable:
            swift = f"FieldUpdate<{swift}>"
        elif nullable:
            optional = True
        if key == "id" and not is_request and not optional:
            identifiable = True
        mark = "?" if optional else ""
        keyword = "var" if is_request else "let"
        members.append(
            doc(schema.get("description"), "  ")
            + f"  public {keyword} {swift_name}: {swift}{mark}\n"
        )
        default = " = nil" if optional else ""
        parameters.append(f"    {swift_name}: {swift}{mark}{default}")
        assignments.append(f"    self.{swift_name} = {swift_name}\n")
        keys.append(f"    case {swift_name}" + (f' = "{key}"' if key != swift_name else "") + "\n")
    conformances = "Encodable" if is_request else "Codable"
    conformances += ", Hashable, Sendable" + (", Identifiable" if identifiable else "")
    text = doc(schemas[schema_name].get("description"))
    text += f"public struct {name}: {conformances} {{\n" + "".join(members)
    if is_request:
        # Swift needs required parameters to be easy to find, so they go first.
        parameters.sort(key=lambda p: p.endswith("= nil"))
        text += "\n  public init(\n" + ",\n".join(parameters) + "\n  ) {\n"
        text += "".join(assignments) + "  }\n"
    return text + "\n  enum CodingKeys: String, CodingKey {\n" + "".join(keys) + "  }\n}\n"


def enum(name: str, values: list[str]) -> str:
    cases = "".join(f'  public static let {enum_case(v)} = Self(rawValue: "{v}")\n' for v in values)
    return (
        doc(ENUM_DOCS[name])
        + f"public struct {name}: RawRepresentable, Codable, Hashable, Sendable {{\n"
        + "  public let rawValue: String\n"
        + "  public init(rawValue: String) { self.rawValue = rawValue }\n\n"
        + cases
        + "}\n"
    )


structs = [struct(name) for name in NAMES]
for methods in spec["paths"].values():
    for operation in methods.values():
        for parameter in operation.get("parameters", []):
            if "enum" in parameter.get("schema", {}):
                swift_type(parameter["schema"], f"{operation['operationId']}.{parameter['name']}")

header = "// Generated from spec/openapi.yaml by Scripts/generate.py. Do not edit.\n\n"
output = ROOT / "Sources/Readwise/Generated"
(output / "Models.swift").write_text(header + "import Foundation\n\n" + "\n".join(structs))
(output / "Values.swift").write_text(
    header
    + "// These are structs and not enums, so a value that Readwise adds later still decodes.\n\n"
    + "\n".join(enum(n, v) for n, v in enum_values.items())
)
(ROOT / "Tests/ReadwiseTests/openapi.json").write_text(
    json.dumps(spec, indent=1, default=str) + "\n"
)
subprocess.run(["swift", "format", "--in-place", "--recursive", output], check=True)
