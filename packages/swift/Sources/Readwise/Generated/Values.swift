// Generated from spec/openapi.yaml by Scripts/generate.py. Do not edit.

// These are structs and not enums, so a value that Readwise adds later still decodes.

/// The type of a book in your Highlights library.
public struct LibraryCategory: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let books = Self(rawValue: "books")
  public static let articles = Self(rawValue: "articles")
  public static let tweets = Self(rawValue: "tweets")
  public static let supplementals = Self(rawValue: "supplementals")
  public static let podcasts = Self(rawValue: "podcasts")
}

/// The type of a document in Reader.
public struct ReaderCategory: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let article = Self(rawValue: "article")
  public static let email = Self(rawValue: "email")
  public static let rss = Self(rawValue: "rss")
  public static let highlight = Self(rawValue: "highlight")
  public static let note = Self(rawValue: "note")
  public static let pdf = Self(rawValue: "pdf")
  public static let epub = Self(rawValue: "epub")
  public static let tweet = Self(rawValue: "tweet")
  public static let video = Self(rawValue: "video")
  public static let podcast = Self(rawValue: "podcast")
}

/// Where a document is in Reader.
public struct ReaderLocation: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let new = Self(rawValue: "new")
  public static let later = Self(rawValue: "later")
  public static let shortlist = Self(rawValue: "shortlist")
  public static let archive = Self(rawValue: "archive")
  public static let feed = Self(rawValue: "feed")
}

/// The part of the request that caused an error.
public struct BooksErrorLocation: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let path = Self(rawValue: "path")
  public static let query = Self(rawValue: "query")
  public static let body = Self(rawValue: "body")
}

/// What is wrong with a field.
public struct BooksErrorDetailCode: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let missing = Self(rawValue: "missing")
  public static let invalidValue = Self(rawValue: "invalid_value")
  public static let notFound = Self(rawValue: "not_found")
  public static let tooManyItems = Self(rawValue: "too_many_items")
}

/// The type of an error from the Books API.
public struct BooksErrorCode: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let invalidRequest = Self(rawValue: "invalid_request")
  public static let invalidValue = Self(rawValue: "invalid_value")
  public static let notFound = Self(rawValue: "not_found")
  public static let unauthenticated = Self(rawValue: "unauthenticated")
  public static let forbidden = Self(rawValue: "forbidden")
  public static let insufficientScope = Self(rawValue: "insufficient_scope")
  public static let payloadTooLarge = Self(rawValue: "payload_too_large")
  public static let rateLimited = Self(rawValue: "rate_limited")
  public static let serverError = Self(rawValue: "server_error")
}

/// The shelf that a book is on.
public struct BookStatus: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let unsorted = Self(rawValue: "unsorted")
  public static let interested = Self(rawValue: "interested")
  public static let wantToRead = Self(rawValue: "want_to_read")
  public static let currentlyReading = Self(rawValue: "currently_reading")
  public static let paused = Self(rawValue: "paused")
  public static let finished = Self(rawValue: "finished")
  public static let didNotFinish = Self(rawValue: "did_not_finish")
  public static let deleted = Self(rawValue: "deleted")
}

/// How a book was added.
public struct BookOrigin: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let bookstoreEbook = Self(rawValue: "bookstore_ebook")
  public static let uploadedEbook = Self(rawValue: "uploaded_ebook")
  public static let physical = Self(rawValue: "physical")
  public static let kindle = Self(rawValue: "kindle")
  public static let audible = Self(rawValue: "audible")
  public static let goodreads = Self(rawValue: "goodreads")
  public static let storygraph = Self(rawValue: "storygraph")
  public static let bookwise = Self(rawValue: "bookwise")
  public static let gloseMigration = Self(rawValue: "glose_migration")
  public static let api = Self(rawValue: "api")
}

/// What happened to one item in a request.
public struct ItemStatus: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let created = Self(rawValue: "created")
  public static let existing = Self(rawValue: "existing")
  public static let error = Self(rawValue: "error")
  public static let updated = Self(rawValue: "updated")
  public static let deleted = Self(rawValue: "deleted")
  public static let added = Self(rawValue: "added")
  public static let removed = Self(rawValue: "removed")
  public static let processing = Self(rawValue: "processing")
}

/// How Readwise matched a book that you added.
public struct BookMatch: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let id = Self(rawValue: "id")
  public static let isbn = Self(rawValue: "isbn")
  public static let asin = Self(rawValue: "asin")
  public static let titleAuthor = Self(rawValue: "title_author")
}

/// The progress of an upload.
public struct UploadStatus: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let pending = Self(rawValue: "pending")
  public static let processing = Self(rawValue: "processing")
  public static let ready = Self(rawValue: "ready")
  public static let failed = Self(rawValue: "failed")
}

/// The format of a book in a reading session.
public struct ReadingFormat: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let paper = Self(rawValue: "paper")
  public static let ebook = Self(rawValue: "ebook")
  public static let audiobook = Self(rawValue: "audiobook")
}

/// How a reading session was recorded.
public struct ReadingSessionOrigin: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let bookwise = Self(rawValue: "bookwise")
  public static let kindle = Self(rawValue: "kindle")
  public static let audible = Self(rawValue: "audible")
  public static let manual = Self(rawValue: "manual")
  public static let api = Self(rawValue: "api")
}

/// The period that reading totals cover.
public struct StatsPeriod: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let year = Self(rawValue: "year")
  public static let allTime = Self(rawValue: "all_time")
}

/// The event that a webhook reports.
public struct WebhookEventType: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let readwiseHighlightCreated = Self(rawValue: "readwise.highlight.created")
  public static let readerAnyDocumentCreated = Self(rawValue: "reader.any_document.created")
  public static let readerFeedDocumentCreated = Self(rawValue: "reader.feed_document.created")
  public static let readerNonFeedDocumentCreated = Self(
    rawValue: "reader.non_feed_document.created")
  public static let readerDocumentTagsUpdated = Self(rawValue: "reader.document.tags_updated")
  public static let readerDocumentFinished = Self(rawValue: "reader.document.finished")
  public static let readerDocumentArchived = Self(rawValue: "reader.document.archived")
  public static let readerDocumentMovedToLater = Self(rawValue: "reader.document.moved_to_later")
  public static let readerDocumentMovedToInbox = Self(rawValue: "reader.document.moved_to_inbox")
  public static let readerDocumentShortlisted = Self(rawValue: "reader.document.shortlisted")
}

/// What the location of a highlight counts.
public struct HighlightLocationType: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let page = Self(rawValue: "page")
  public static let location = Self(rawValue: "location")
  public static let unspecified = Self(rawValue: "none")
  public static let order = Self(rawValue: "order")
  public static let offset = Self(rawValue: "offset")
  public static let timeOffset = Self(rawValue: "time_offset")
}

/// The color of a highlight.
public struct HighlightColor: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let yellow = Self(rawValue: "yellow")
  public static let blue = Self(rawValue: "blue")
  public static let pink = Self(rawValue: "pink")
  public static let orange = Self(rawValue: "orange")
  public static let green = Self(rawValue: "green")
  public static let purple = Self(rawValue: "purple")
}

/// The type of a reading device.
public struct DeviceType: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let handset = Self(rawValue: "Handset")
  public static let tablet = Self(rawValue: "Tablet")
  public static let eReader = Self(rawValue: "E-Reader")
}

/// The order of a list of books.
public struct BookOrder: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let created = Self(rawValue: "created")
  public static let createdDescending = Self(rawValue: "-created")
  public static let updated = Self(rawValue: "updated")
  public static let finishedReadingAtDescending = Self(rawValue: "-finished_reading_at")
}

/// The order of a list of uploads.
public struct UploadOrder: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let created = Self(rawValue: "created")
  public static let createdDescending = Self(rawValue: "-created")
  public static let updated = Self(rawValue: "updated")
}

/// The order of a list of reading sessions.
public struct ReadingSessionOrder: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let startedAt = Self(rawValue: "started_at")
  public static let startedAtDescending = Self(rawValue: "-started_at")
  public static let updated = Self(rawValue: "updated")
  public static let totalTimeSecondsDescending = Self(rawValue: "-total_time_seconds")
}

/// The order of a list of public tokens.
public struct PublicTokenOrder: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let created = Self(rawValue: "created")
  public static let createdDescending = Self(rawValue: "-created")
}

/// The order of a list of published books.
public struct PublicBookOrder: RawRepresentable, Codable, Hashable, Sendable {
  public let rawValue: String
  public init(rawValue: String) { self.rawValue = rawValue }

  public static let finishedReadingAtDescending = Self(rawValue: "-finished_reading_at")
  public static let startedReadingAtDescending = Self(rawValue: "-started_reading_at")
}
