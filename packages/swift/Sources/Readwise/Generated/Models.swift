// Generated from spec/openapi.yaml by Scripts/generate.py. Do not edit.

import Foundation

/// A tag on a highlight or a highlight book.
public struct HighlightTag: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let name: String

  enum CodingKeys: String, CodingKey {
    case id
    case name
  }
}

/// A tag as embedded in a highlight book.
public struct LibraryBookTag: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let name: String
  /// Book id. Undocumented, but returned by the book list.
  public let userBook: Int?

  enum CodingKeys: String, CodingKey {
    case id
    case name
    case userBook = "user_book"
  }
}

/// A source of highlights: a book, article, tweet thread or podcast. Not the same as a
/// `Book` in the Books API.
public struct LibraryBook: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let title: String
  public let author: String?
  public let category: LibraryCategory
  public let source: String
  public let numHighlights: Int
  public let lastHighlightAt: Date?
  public let updated: Date?
  public let coverImageURL: String?
  public let highlightsURL: String
  public let sourceURL: String?
  public let asin: String?
  public let tags: [LibraryBookTag]
  public let documentNote: String?
  /// Not shown in the documented detail and update responses.
  public let resurfaceWeighting: Double?
  /// Not shown in the documented detail and update responses.
  public let sourceSyncsAllBooksTogether: Bool?

  enum CodingKeys: String, CodingKey {
    case id
    case title
    case author
    case category
    case source
    case numHighlights = "num_highlights"
    case lastHighlightAt = "last_highlight_at"
    case updated
    case coverImageURL = "cover_image_url"
    case highlightsURL = "highlights_url"
    case sourceURL = "source_url"
    case asin
    case tags
    case documentNote = "document_note"
    case resurfaceWeighting = "resurface_weighting"
    case sourceSyncsAllBooksTogether = "source_syncs_all_books_together"
  }
}

public struct SavedLibraryBook: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let title: String
  public let author: String?
  public let category: LibraryCategory
  public let source: String
  public let numHighlights: Int
  public let lastHighlightAt: Date?
  public let updated: Date?
  public let coverImageURL: String?
  public let highlightsURL: String
  public let sourceURL: String?
  public let asin: String?
  public let tags: [LibraryBookTag]
  public let documentNote: String?
  /// Not shown in the documented detail and update responses.
  public let resurfaceWeighting: Double?
  /// Not shown in the documented detail and update responses.
  public let sourceSyncsAllBooksTogether: Bool?
  /// Ids of the highlights this request created or updated.
  public let modifiedHighlights: [Int]

  enum CodingKeys: String, CodingKey {
    case id
    case title
    case author
    case category
    case source
    case numHighlights = "num_highlights"
    case lastHighlightAt = "last_highlight_at"
    case updated
    case coverImageURL = "cover_image_url"
    case highlightsURL = "highlights_url"
    case sourceURL = "source_url"
    case asin
    case tags
    case documentNote = "document_note"
    case resurfaceWeighting = "resurface_weighting"
    case sourceSyncsAllBooksTogether = "source_syncs_all_books_together"
    case modifiedHighlights = "modified_highlights"
  }
}

public struct Highlight: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let text: String
  public let note: String?
  public let location: Int?
  public let locationType: String
  public let highlightedAt: Date?
  public let createdAt: Date?
  public let url: String?
  /// Can be an empty string.
  public let color: String?
  public let updated: Date
  public let bookID: Int
  public let externalID: String?
  public let tags: [HighlightTag]
  public let endLocation: Int?
  public let readwiseURL: String

  enum CodingKeys: String, CodingKey {
    case id
    case text
    case note
    case location
    case locationType = "location_type"
    case highlightedAt = "highlighted_at"
    case createdAt = "created_at"
    case url
    case color
    case updated
    case bookID = "book_id"
    case externalID = "external_id"
    case tags
    case endLocation = "end_location"
    case readwiseURL = "readwise_url"
  }
}

public struct ExportedHighlight: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let isDeleted: Bool
  public let text: String
  public let location: Int?
  public let locationType: String
  public let note: String?
  public let color: String?
  public let highlightedAt: Date?
  public let createdAt: Date?
  public let updatedAt: Date
  public let externalID: String?
  public let endLocation: Int?
  public let url: String?
  public let bookID: Int
  public let tags: [HighlightTag]
  public let isFavorite: Bool
  public let isDiscard: Bool
  public let readwiseURL: String

  enum CodingKeys: String, CodingKey {
    case id
    case isDeleted = "is_deleted"
    case text
    case location
    case locationType = "location_type"
    case note
    case color
    case highlightedAt = "highlighted_at"
    case createdAt = "created_at"
    case updatedAt = "updated_at"
    case externalID = "external_id"
    case endLocation = "end_location"
    case url
    case bookID = "book_id"
    case tags
    case isFavorite = "is_favorite"
    case isDiscard = "is_discard"
    case readwiseURL = "readwise_url"
  }
}

public struct ExportedBook: Codable, Hashable, Sendable {
  public let userBookID: Int
  public let isDeleted: Bool
  public let title: String
  public let author: String?
  public let readableTitle: String
  public let source: String
  public let coverImageURL: String?
  public let uniqueURL: String?
  public let bookTags: [HighlightTag]
  public let category: LibraryCategory
  public let documentNote: String?
  public let summary: String?
  public let readwiseURL: String
  public let sourceURL: String?
  /// Id in the source system. Currently only set when `source` is `reader`.
  public let externalID: String?
  public let asin: String?
  public let highlights: [ExportedHighlight]

  enum CodingKeys: String, CodingKey {
    case userBookID = "user_book_id"
    case isDeleted = "is_deleted"
    case title
    case author
    case readableTitle = "readable_title"
    case source
    case coverImageURL = "cover_image_url"
    case uniqueURL = "unique_url"
    case bookTags = "book_tags"
    case category
    case documentNote = "document_note"
    case summary
    case readwiseURL = "readwise_url"
    case sourceURL = "source_url"
    case externalID = "external_id"
    case asin
    case highlights
  }
}

public struct DailyReviewHighlight: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let text: String
  public let title: String
  public let author: String?
  public let url: String?
  public let sourceURL: String?
  public let sourceType: String
  public let category: String?
  public let locationType: String
  public let location: Int?
  public let note: String?
  public let highlightedAt: Date?
  public let highlightURL: String?
  public let imageURL: String?
  public let apiSource: String?
  /// Undocumented.
  public let userBookID: Int?

  enum CodingKeys: String, CodingKey {
    case id
    case text
    case title
    case author
    case url
    case sourceURL = "source_url"
    case sourceType = "source_type"
    case category
    case locationType = "location_type"
    case location
    case note
    case highlightedAt = "highlighted_at"
    case highlightURL = "highlight_url"
    case imageURL = "image_url"
    case apiSource = "api_source"
    case userBookID = "user_book_id"
  }
}

public struct DailyReview: Codable, Hashable, Sendable {
  public let reviewID: Int
  public let reviewURL: String
  public let reviewCompleted: Bool
  public let highlights: [DailyReviewHighlight]

  enum CodingKeys: String, CodingKey {
    case reviewID = "review_id"
    case reviewURL = "review_url"
    case reviewCompleted = "review_completed"
    case highlights
  }
}

public struct CompletedDailyReview: Codable, Hashable, Sendable {
  public let reviewID: Int
  public let reviewCompleted: Bool

  enum CodingKeys: String, CodingKey {
    case reviewID = "review_id"
    case reviewCompleted = "review_completed"
  }
}

public struct SavedDocument: Codable, Hashable, Sendable, Identifiable {
  public let id: String
  public let url: String

  enum CodingKeys: String, CodingKey {
    case id
    case url
  }
}

public struct ReaderDocumentTag: Codable, Hashable, Sendable {
  public let name: String?
  public let type: String?
  /// Unix time in milliseconds.
  public let created: Int?

  enum CodingKeys: String, CodingKey {
    case name
    case type
    case created
  }
}

/// A document in Reader. Highlights and notes are documents too.
public struct ReaderDocument: Codable, Hashable, Sendable, Identifiable {
  public let id: String
  public let url: String
  public let sourceURL: String?
  public let title: String?
  public let author: String?
  public let source: String?
  /// `podcast` is undocumented.
  public let category: ReaderCategory
  public let location: ReaderLocation?
  /// Tags by tag key.
  public let tags: [String: ReaderDocumentTag]?
  public let siteName: String?
  public let wordCount: Int?
  public let readingTime: String?
  public let createdAt: Date
  public let updatedAt: Date
  public let notes: String?
  public let publishedDate: String?
  public let summary: String?
  public let imageURL: String?
  /// Set on highlights and notes: the document or highlight they belong to.
  public let parentID: String?
  /// Fraction from 0 to 1.
  public let readingProgress: Double?
  public let firstOpenedAt: Date?
  public let lastOpenedAt: Date?
  public let savedAt: Date?
  public let lastMovedAt: Date?
  /// Undocumented. Set on highlights and notes, null on other documents.
  public let content: String?
  public let listeningTime: String?
  /// Highlights only: character offset in the parent's plain text.
  public let highlightOffset: Int?
  /// Highlights only: `<start>,<end>` DOM positions in the parent's `html_content`.
  public let highlightLocation: String?
  /// Only with `withHtmlContent=true`.
  public let htmlContent: String?
  /// Only with `withRawSourceUrl=true`. Valid for one hour.
  public let rawSourceURL: String?

  enum CodingKeys: String, CodingKey {
    case id
    case url
    case sourceURL = "source_url"
    case title
    case author
    case source
    case category
    case location
    case tags
    case siteName = "site_name"
    case wordCount = "word_count"
    case readingTime = "reading_time"
    case createdAt = "created_at"
    case updatedAt = "updated_at"
    case notes
    case publishedDate = "published_date"
    case summary
    case imageURL = "image_url"
    case parentID = "parent_id"
    case readingProgress = "reading_progress"
    case firstOpenedAt = "first_opened_at"
    case lastOpenedAt = "last_opened_at"
    case savedAt = "saved_at"
    case lastMovedAt = "last_moved_at"
    case content
    case listeningTime = "listening_time"
    case highlightOffset = "highlight_offset"
    case highlightLocation = "highlight_location"
    case htmlContent = "html_content"
    case rawSourceURL = "raw_source_url"
  }
}

public struct BulkUpdateDocumentResult: Codable, Hashable, Sendable, Identifiable {
  public let id: String
  public let success: Bool
  /// Set when `success` is false.
  public let error: String?

  enum CodingKeys: String, CodingKey {
    case id
    case success
    case error
  }
}

public struct ReaderTag: Codable, Hashable, Sendable {
  /// Use with the `tag` filter of Document LIST.
  public let key: String
  public let name: String

  enum CodingKeys: String, CodingKey {
    case key
    case name
  }
}

public struct BooksErrorDetail: Codable, Hashable, Sendable {
  public let location: BooksErrorLocation
  /// Dotted path, such as `items.2.product.isbn`.
  public let field: String
  public let code: BooksErrorDetailCode
  public let message: String

  enum CodingKeys: String, CodingKey {
    case location
    case field
    case code
    case message
  }
}

public struct BooksError: Codable, Hashable, Sendable {
  public let code: BooksErrorCode
  /// Never repeats the value you sent.
  public let message: String
  public let details: [BooksErrorDetail]

  enum CodingKeys: String, CodingKey {
    case code
    case message
    case details
  }
}

/// One edition in the Books catalog.
public struct Product: Codable, Hashable, Sendable, Identifiable {
  /// Catalog product id. A string, because the value is too large for a JavaScript number.
  public let id: String
  public let title: String?
  public let author: String?
  public let format: String?
  /// ISBN-13.
  public let isbn: String?
  public let asin: String?
  public let languageCode: String?
  public let publishingDate: String?
  public let pageCount: Int?
  public let wordCount: Int?
  /// Publisher description.
  public let summary: String?
  public let coverURL: String?
  /// Cover image 320 pixels wide.
  public let coverThumbnailURL: String?
  public let storeURL: String?

  enum CodingKeys: String, CodingKey {
    case id
    case title
    case author
    case format
    case isbn
    case asin
    case languageCode = "language_code"
    case publishingDate = "publishing_date"
    case pageCount = "page_count"
    case wordCount = "word_count"
    case summary
    case coverURL = "cover_url"
    case coverThumbnailURL = "cover_thumbnail_url"
    case storeURL = "store_url"
  }
}

/// One entry in the user's Books library.
public struct Book: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let title: String?
  public let author: String?
  /// Shelf.
  public let status: BookStatus
  /// Hidden from the user's profile and feed.
  public let isPrivate: Bool
  public let creationOrigin: BookOrigin
  /// Fraction from 0 to 1.
  public let progress: Double?
  public let startedReadingAt: Date?
  public let finishedReadingAt: Date?
  public let statusChangedAt: Date?
  /// 0.25 to 5, in steps of 0.25.
  public let rating: Double?
  public let review: String?
  /// Private note. Read only.
  public let note: String?
  public let manualTotalPages: Int?
  public let manualTotalSeconds: Int?
  public let listIDs: [String]
  public let product: Product?
  public let created: Date
  /// Not changed by edits to rating, review, note or progress.
  public let updated: Date

  enum CodingKeys: String, CodingKey {
    case id
    case title
    case author
    case status
    case isPrivate = "is_private"
    case creationOrigin = "creation_origin"
    case progress
    case startedReadingAt = "started_reading_at"
    case finishedReadingAt = "finished_reading_at"
    case statusChangedAt = "status_changed_at"
    case rating
    case review
    case note
    case manualTotalPages = "manual_total_pages"
    case manualTotalSeconds = "manual_total_seconds"
    case listIDs = "list_ids"
    case product
    case created
    case updated
  }
}

public struct CreateBookResult: Codable, Hashable, Sendable {
  public let status: ItemStatus
  public let matchedBy: BookMatch?
  public let bookID: Int?
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case status
    case matchedBy = "matched_by"
    case bookID = "book_id"
    case error
  }
}

public struct UpdateBookResult: Codable, Hashable, Sendable {
  public let id: Int?
  public let status: ItemStatus
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case id
    case status
    case error
  }
}

public struct DeleteBookResult: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let status: ItemStatus
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case id
    case status
    case error
  }
}

/// A named collection of books.
public struct BookList: Codable, Hashable, Sendable, Identifiable {
  public let id: String
  public let name: String
  /// Empty when the list has none.
  public let description: String
  /// Leaves out books on the deleted shelf.
  public let bookCount: Int
  public let created: Date?
  public let updated: Date?

  enum CodingKeys: String, CodingKey {
    case id
    case name
    case description
    case bookCount = "book_count"
    case created
    case updated
  }
}

public struct ListMembershipResult: Codable, Hashable, Sendable, Identifiable {
  /// Book id.
  public let id: Int
  public let status: ItemStatus
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case id
    case status
    case error
  }
}

/// An EPUB file on its way into the library. `book` is null until `upload_status` is
/// `ready`.
public struct Upload: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let fileName: String
  public let uploadStatus: UploadStatus
  /// When the upload URL stops working.
  public let expiresAt: Date
  public let book: Book?
  public let created: Date
  public let updated: Date

  enum CodingKeys: String, CodingKey {
    case id
    case fileName = "file_name"
    case uploadStatus = "upload_status"
    case expiresAt = "expires_at"
    case book
    case created
    case updated
  }
}

public struct CreateUploadResult: Codable, Hashable, Sendable {
  public let status: ItemStatus
  public let upload: Upload?
  /// URL to PUT the file to. Works for 30 minutes.
  public let uploadURL: String?
  /// Headers the PUT must send.
  public let uploadHeaders: [String: String]?
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case status
    case upload
    case uploadURL = "upload_url"
    case uploadHeaders = "upload_headers"
    case error
  }
}

public struct CompleteUploadResult: Codable, Hashable, Sendable {
  public let status: ItemStatus
  public let upload: Upload?
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case status
    case upload
    case error
  }
}

public struct Device: Codable, Hashable, Sendable {
  public let model: String?
  /// Not limited to the values accepted when recording.
  public let type: String?
  public let vendor: String?

  enum CodingKeys: String, CodingKey {
    case model
    case type
    case vendor
  }
}

/// One period of reading in one book.
public struct ReadingSession: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let bookID: Int
  public let startedAt: Date
  /// null while a session in the app is running.
  public let endedAt: Date?
  public let pausedSeconds: Int
  /// Reading time without pauses.
  public let totalTimeSeconds: Int?
  public let totalXP: Int?
  public let totalHighlights: Int?
  /// Decides which position fields are set.
  public let format: ReadingFormat?
  /// For `ebook`.
  public let percentAtStart: Double?
  /// For `ebook`.
  public let percentAtEnd: Double?
  /// For `paper`.
  public let pageAtStart: Int?
  /// For `paper`.
  public let pageAtEnd: Int?
  /// For `audiobook`.
  public let secondsAtStart: Int?
  /// For `audiobook`.
  public let secondsAtEnd: Int?
  public let timezone: String?
  /// Day of the session in its time zone.
  public let localDate: String?
  public let origin: ReadingSessionOrigin
  public let device: Device?
  /// Caption on the feed post.
  public let caption: String?
  /// null when the session is not in the feed.
  public let publishedAt: Date?
  public let created: Date
  /// Not changed by caption edits.
  public let updated: Date
  public let deletedAt: Date?
  public let isDeleted: Bool

  enum CodingKeys: String, CodingKey {
    case id
    case bookID = "book_id"
    case startedAt = "started_at"
    case endedAt = "ended_at"
    case pausedSeconds = "paused_seconds"
    case totalTimeSeconds = "total_time_seconds"
    case totalXP = "total_xp"
    case totalHighlights = "total_highlights"
    case format
    case percentAtStart = "percent_at_start"
    case percentAtEnd = "percent_at_end"
    case pageAtStart = "page_at_start"
    case pageAtEnd = "page_at_end"
    case secondsAtStart = "seconds_at_start"
    case secondsAtEnd = "seconds_at_end"
    case timezone
    case localDate = "local_date"
    case origin
    case device
    case caption
    case publishedAt = "published_at"
    case created
    case updated
    case deletedAt = "deleted_at"
    case isDeleted = "is_deleted"
  }
}

public struct CreateSessionResult: Codable, Hashable, Sendable {
  public let status: ItemStatus
  public let sessionID: Int?
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case status
    case sessionID = "session_id"
    case error
  }
}

public struct UpdateSessionResult: Codable, Hashable, Sendable {
  public let id: Int?
  public let status: ItemStatus
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case id
    case status
    case error
  }
}

public struct DeleteSessionResult: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let status: ItemStatus
  public let error: BooksError?

  enum CodingKeys: String, CodingKey {
    case id
    case status
    case error
  }
}

public struct ReadingDay: Codable, Hashable, Sendable {
  public let date: String
  public let sessionCount: Int
  public let totalTimeSeconds: Int
  public let totalXP: Int
  public let bookIDs: [Int]

  enum CodingKeys: String, CodingKey {
    case date
    case sessionCount = "session_count"
    case totalTimeSeconds = "total_time_seconds"
    case totalXP = "total_xp"
    case bookIDs = "book_ids"
  }
}

public struct StatsSummary: Codable, Hashable, Sendable {
  public let period: StatsPeriod
  public let year: Int?
  public let booksStarted: Int
  public let booksFinished: Int
  public let sessionCount: Int
  public let totalTimeSeconds: Int
  public let totalXP: Int
  public let readingDays: Int
  /// Reading goal for the year.
  public let targetBooksRead: Int?

  enum CodingKeys: String, CodingKey {
    case period
    case year
    case booksStarted = "books_started"
    case booksFinished = "books_finished"
    case sessionCount = "session_count"
    case totalTimeSeconds = "total_time_seconds"
    case totalXP = "total_xp"
    case readingDays = "reading_days"
    case targetBooksRead = "target_books_read"
  }
}

public struct PublicToken: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let name: String?
  public let tokenPrefix: String
  /// Account id, used in public feed URLs.
  public let profileID: Int
  public let created: Date

  enum CodingKeys: String, CodingKey {
    case id
    case name
    case tokenPrefix = "token_prefix"
    case profileID = "profile_id"
    case created
  }
}

public struct CreatedPublicToken: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let name: String?
  public let tokenPrefix: String
  /// Account id, used in public feed URLs.
  public let profileID: Int
  public let created: Date
  /// The token value. Shown once.
  public let token: String

  enum CodingKeys: String, CodingKey {
    case id
    case name
    case tokenPrefix = "token_prefix"
    case profileID = "profile_id"
    case created
    case token
  }
}

public struct PublicProduct: Codable, Hashable, Sendable, Identifiable {
  /// Catalog product id. A string, because the value is too large for a JavaScript number.
  public let id: String
  public let title: String?
  public let author: String?
  public let isbn: String?
  public let coverURL: String?
  public let storeURL: String?

  enum CodingKeys: String, CodingKey {
    case id
    case title
    case author
    case isbn
    case coverURL = "cover_url"
    case storeURL = "store_url"
  }
}

public struct PublicBook: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let title: String?
  public let author: String?
  public let status: BookStatus
  public let startedReadingAt: Date?
  public let finishedReadingAt: Date?
  public let rating: Double?
  public let review: String?
  public let product: PublicProduct?

  enum CodingKeys: String, CodingKey {
    case id
    case title
    case author
    case status
    case startedReadingAt = "started_reading_at"
    case finishedReadingAt = "finished_reading_at"
    case rating
    case review
    case product
  }
}

public struct PublicStats: Codable, Hashable, Sendable {
  public let username: String?
  /// null for all time.
  public let year: Int?
  public let booksFinished: Int
  public let sessionCount: Int
  public let totalTimeSeconds: Int
  public let totalXP: Int

  enum CodingKeys: String, CodingKey {
    case username
    case year
    case booksFinished = "books_finished"
    case sessionCount = "session_count"
    case totalTimeSeconds = "total_time_seconds"
    case totalXP = "total_xp"
  }
}

public struct HighlightWebhook: Codable, Hashable, Sendable, Identifiable {
  public let id: Int
  public let text: String
  public let note: String?
  public let location: Int?
  public let locationType: String
  public let highlightedAt: Date?
  public let url: String?
  /// Can be an empty string.
  public let color: String?
  public let updated: Date
  public let bookID: Int
  public let tags: [HighlightTag]
  public let eventType: WebhookEventType
  /// Secret of the webhook. Compare it with the one shown in your webhook settings.
  public let secret: String

  enum CodingKeys: String, CodingKey {
    case id
    case text
    case note
    case location
    case locationType = "location_type"
    case highlightedAt = "highlighted_at"
    case url
    case color
    case updated
    case bookID = "book_id"
    case tags
    case eventType = "event_type"
    case secret
  }
}

public struct ReaderDocumentWebhook: Codable, Hashable, Sendable, Identifiable {
  public let id: String
  public let url: String
  public let sourceURL: String?
  public let title: String?
  public let author: String?
  public let source: String?
  /// `podcast` is undocumented.
  public let category: ReaderCategory
  public let location: ReaderLocation?
  /// Tags by tag key.
  public let tags: [String: ReaderDocumentTag]?
  public let siteName: String?
  public let wordCount: Int?
  public let readingTime: String?
  public let createdAt: Date
  public let updatedAt: Date
  public let notes: String?
  public let publishedDate: String?
  public let summary: String?
  public let imageURL: String?
  /// Set on highlights and notes: the document or highlight they belong to.
  public let parentID: String?
  /// Fraction from 0 to 1.
  public let readingProgress: Double?
  public let firstOpenedAt: Date?
  public let lastOpenedAt: Date?
  public let savedAt: Date?
  public let lastMovedAt: Date?
  public let content: String?
  public let eventType: WebhookEventType
  /// Secret of the webhook. Compare it with the one shown in your webhook settings.
  public let secret: String

  enum CodingKeys: String, CodingKey {
    case id
    case url
    case sourceURL = "source_url"
    case title
    case author
    case source
    case category
    case location
    case tags
    case siteName = "site_name"
    case wordCount = "word_count"
    case readingTime = "reading_time"
    case createdAt = "created_at"
    case updatedAt = "updated_at"
    case notes
    case publishedDate = "published_date"
    case summary
    case imageURL = "image_url"
    case parentID = "parent_id"
    case readingProgress = "reading_progress"
    case firstOpenedAt = "first_opened_at"
    case lastOpenedAt = "last_opened_at"
    case savedAt = "saved_at"
    case lastMovedAt = "last_moved_at"
    case content
    case eventType = "event_type"
    case secret
  }
}

public struct NewHighlight: Encodable, Hashable, Sendable {
  /// The highlight text.
  public var text: String
  /// Title of the book, article or podcast. Without one, the highlight goes into a generic
  /// "Quotes" book.
  public var title: String?
  /// Author of the source.
  public var author: String?
  /// Cover image URL of the source.
  public var imageURL: String?
  /// URL of the source.
  public var sourceURL: String?
  /// Unique identifier of your app, with no spaces. `book`, `article` and `podcast` are
  /// accepted for legacy integrations.
  public var sourceType: String?
  /// Defaults to `articles` when `source_url` is set, otherwise `books`.
  public var category: LibraryCategory?
  /// Note on the highlight. Supports inline tagging.
  public var note: String?
  /// Position in the source, used for ordering. Seconds from the start when `location_type`
  /// is `time_offset`.
  public var location: Int?
  /// If this is not `order`, also send `location`.
  public var locationType: HighlightLocationType?
  /// When the highlight was taken. Defaults to UTC when no offset is given.
  public var highlightedAt: Date?
  /// Unique URL of the highlight. Sending the same URL with new text updates the existing
  /// highlight.
  public var highlightURL: String?

  public init(
    text: String,
    title: String? = nil,
    author: String? = nil,
    imageURL: String? = nil,
    sourceURL: String? = nil,
    sourceType: String? = nil,
    category: LibraryCategory? = nil,
    note: String? = nil,
    location: Int? = nil,
    locationType: HighlightLocationType? = nil,
    highlightedAt: Date? = nil,
    highlightURL: String? = nil
  ) {
    self.text = text
    self.title = title
    self.author = author
    self.imageURL = imageURL
    self.sourceURL = sourceURL
    self.sourceType = sourceType
    self.category = category
    self.note = note
    self.location = location
    self.locationType = locationType
    self.highlightedAt = highlightedAt
    self.highlightURL = highlightURL
  }

  enum CodingKeys: String, CodingKey {
    case text
    case title
    case author
    case imageURL = "image_url"
    case sourceURL = "source_url"
    case sourceType = "source_type"
    case category
    case note
    case location
    case locationType = "location_type"
    case highlightedAt = "highlighted_at"
    case highlightURL = "highlight_url"
  }
}

public struct HighlightUpdate: Encodable, Hashable, Sendable {
  public var text: String?
  public var note: String?
  /// Documented as a string, but described as an integer and returned as one.
  public var location: Int?
  public var url: String?
  public var color: HighlightColor?

  public init(
    text: String? = nil,
    note: String? = nil,
    location: Int? = nil,
    url: String? = nil,
    color: HighlightColor? = nil
  ) {
    self.text = text
    self.note = note
    self.location = location
    self.url = url
    self.color = color
  }

  enum CodingKeys: String, CodingKey {
    case text
    case note
    case location
    case url
    case color
  }
}

public struct LibraryBookUpdate: Encodable, Hashable, Sendable {
  /// Shown in place of the original title.
  public var titleOverride: String?
  /// Shown in place of the original author.
  public var authorOverride: String?
  public var category: LibraryCategory?
  /// Base64 image or data URI. JPEG, PNG, GIF or WebP. null restores the default cover.
  public var coverImage: FieldUpdate<String>?

  public init(
    titleOverride: String? = nil,
    authorOverride: String? = nil,
    category: LibraryCategory? = nil,
    coverImage: FieldUpdate<String>? = nil
  ) {
    self.titleOverride = titleOverride
    self.authorOverride = authorOverride
    self.category = category
    self.coverImage = coverImage
  }

  enum CodingKeys: String, CodingKey {
    case titleOverride = "title_override"
    case authorOverride = "author_override"
    case category
    case coverImage = "cover_image"
  }
}

public struct NewDocument: Encodable, Hashable, Sendable {
  /// The document's unique URL. Use a made-up value such as `https://yourapp.com#document1`
  /// if there is none.
  public var url: String
  /// Document content. When omitted, Reader scrapes `url`.
  public var html: String?
  /// Clean the HTML and parse its metadata. Only valid with `html`.
  public var shouldCleanHTML: Bool?
  /// Overwrites the original title.
  public var title: String?
  /// Overwrites the original author.
  public var author: String?
  public var summary: String?
  /// Language code, such as `en` or `en-US`.
  public var language: String?
  /// ISO 8601 date or datetime. Defaults to UTC.
  public var publishedDate: String?
  /// Cover image URL.
  public var imageURL: String?
  /// Falls back to the user's default location if this one is not enabled in their
  /// settings.
  public var location: ReaderLocation?
  /// Guessed from the URL when omitted.
  public var category: ReaderCategory?
  /// Source of the document.
  public var savedUsing: String?
  /// Tag names.
  public var tags: [String]?
  /// Top-level note on the document.
  public var notes: String?

  public init(
    url: String,
    html: String? = nil,
    shouldCleanHTML: Bool? = nil,
    title: String? = nil,
    author: String? = nil,
    summary: String? = nil,
    language: String? = nil,
    publishedDate: String? = nil,
    imageURL: String? = nil,
    location: ReaderLocation? = nil,
    category: ReaderCategory? = nil,
    savedUsing: String? = nil,
    tags: [String]? = nil,
    notes: String? = nil
  ) {
    self.url = url
    self.html = html
    self.shouldCleanHTML = shouldCleanHTML
    self.title = title
    self.author = author
    self.summary = summary
    self.language = language
    self.publishedDate = publishedDate
    self.imageURL = imageURL
    self.location = location
    self.category = category
    self.savedUsing = savedUsing
    self.tags = tags
    self.notes = notes
  }

  enum CodingKeys: String, CodingKey {
    case url
    case html
    case shouldCleanHTML = "should_clean_html"
    case title
    case author
    case summary
    case language
    case publishedDate = "published_date"
    case imageURL = "image_url"
    case location
    case category
    case savedUsing = "saved_using"
    case tags
    case notes
  }
}

public struct NewReaderHighlight: Encodable, Hashable, Sendable {
  /// Id of the document to highlight.
  public var parentID: String
  /// The passage to highlight, as it reads in the parent's content. A 400 is returned if it
  /// cannot be found.
  public var content: String
  public var category: ReaderCategory?
  /// Note on the highlight. An empty string clears an existing note.
  public var notes: String?
  public var savedUsing: String?
  /// Tag names.
  public var tags: [String]?

  public init(
    parentID: String,
    content: String,
    category: ReaderCategory? = nil,
    notes: String? = nil,
    savedUsing: String? = nil,
    tags: [String]? = nil
  ) {
    self.parentID = parentID
    self.content = content
    self.category = category
    self.notes = notes
    self.savedUsing = savedUsing
    self.tags = tags
  }

  enum CodingKeys: String, CodingKey {
    case parentID = "parent_id"
    case content
    case category
    case notes
    case savedUsing = "saved_using"
    case tags
  }
}

/// Omitted fields are unchanged. Highlights accept only `notes` and `tags`.
public struct DocumentUpdate: Encodable, Hashable, Sendable {
  /// Overwrites the original title.
  public var title: String?
  /// Overwrites the original author.
  public var author: String?
  public var summary: String?
  /// Language code, such as `en` or `en-US`.
  public var language: String?
  /// ISO 8601 date or datetime. Defaults to UTC.
  public var publishedDate: String?
  /// Cover image URL.
  public var imageURL: String?
  /// true fills in `first_opened_at` and `last_opened_at`; false clears them.
  public var seen: Bool?
  /// Fraction from 0 to 1. Not supported for PDFs.
  public var readingProgress: Double?
  /// Falls back to the user's default location if this one is not enabled in their
  /// settings.
  public var location: ReaderLocation?
  public var category: ReaderCategory?
  /// Tag names. Replaces all existing tags.
  public var tags: [String]?
  /// Replaces the note. An empty string clears it.
  public var notes: String?

  public init(
    title: String? = nil,
    author: String? = nil,
    summary: String? = nil,
    language: String? = nil,
    publishedDate: String? = nil,
    imageURL: String? = nil,
    seen: Bool? = nil,
    readingProgress: Double? = nil,
    location: ReaderLocation? = nil,
    category: ReaderCategory? = nil,
    tags: [String]? = nil,
    notes: String? = nil
  ) {
    self.title = title
    self.author = author
    self.summary = summary
    self.language = language
    self.publishedDate = publishedDate
    self.imageURL = imageURL
    self.seen = seen
    self.readingProgress = readingProgress
    self.location = location
    self.category = category
    self.tags = tags
    self.notes = notes
  }

  enum CodingKeys: String, CodingKey {
    case title
    case author
    case summary
    case language
    case publishedDate = "published_date"
    case imageURL = "image_url"
    case seen
    case readingProgress = "reading_progress"
    case location
    case category
    case tags
    case notes
  }
}

public struct BulkDocumentUpdate: Encodable, Hashable, Sendable {
  /// Document to update.
  public var id: String
  /// Overwrites the original title.
  public var title: String?
  /// Overwrites the original author.
  public var author: String?
  public var summary: String?
  /// Language code, such as `en` or `en-US`.
  public var language: String?
  /// ISO 8601 date or datetime. Defaults to UTC.
  public var publishedDate: String?
  /// Cover image URL.
  public var imageURL: String?
  /// true fills in `first_opened_at` and `last_opened_at`; false clears them.
  public var seen: Bool?
  /// Fraction from 0 to 1. Not supported for PDFs.
  public var readingProgress: Double?
  /// Falls back to the user's default location if this one is not enabled in their
  /// settings.
  public var location: ReaderLocation?
  public var category: ReaderCategory?
  /// Tag names. Replaces all existing tags.
  public var tags: [String]?
  /// Replaces the note. An empty string clears it.
  public var notes: String?

  public init(
    id: String,
    title: String? = nil,
    author: String? = nil,
    summary: String? = nil,
    language: String? = nil,
    publishedDate: String? = nil,
    imageURL: String? = nil,
    seen: Bool? = nil,
    readingProgress: Double? = nil,
    location: ReaderLocation? = nil,
    category: ReaderCategory? = nil,
    tags: [String]? = nil,
    notes: String? = nil
  ) {
    self.id = id
    self.title = title
    self.author = author
    self.summary = summary
    self.language = language
    self.publishedDate = publishedDate
    self.imageURL = imageURL
    self.seen = seen
    self.readingProgress = readingProgress
    self.location = location
    self.category = category
    self.tags = tags
    self.notes = notes
  }

  enum CodingKeys: String, CodingKey {
    case id
    case title
    case author
    case summary
    case language
    case publishedDate = "published_date"
    case imageURL = "image_url"
    case seen
    case readingProgress = "reading_progress"
    case location
    case category
    case tags
    case notes
  }
}

/// Send one identity: `id`, `isbn`, `asin`, or `title` with `author`. They are tried in
/// that order.
public struct ProductIdentity: Encodable, Hashable, Sendable {
  /// Catalog product id of any edition.
  public var id: String?
  /// ISBN-10 or ISBN-13. Hyphens allowed.
  public var isbn: String?
  public var asin: String?
  /// Send with `author`.
  public var title: String?
  /// Send with `title`.
  public var author: String?

  public init(
    id: String? = nil,
    isbn: String? = nil,
    asin: String? = nil,
    title: String? = nil,
    author: String? = nil
  ) {
    self.id = id
    self.isbn = isbn
    self.asin = asin
    self.title = title
    self.author = author
  }

  enum CodingKeys: String, CodingKey {
    case id
    case isbn
    case asin
    case title
    case author
  }
}

public struct NewBook: Encodable, Hashable, Sendable {
  public var product: ProductIdentity
  /// Shelf.
  public var status: BookStatus?
  public var startedReadingAt: Date?
  public var finishedReadingAt: Date?
  /// 0.25 to 5, in steps of 0.25.
  public var rating: Double?
  public var review: String?
  /// Pages in the paper copy. Set it before recording paper sessions.
  public var manualTotalPages: Int?
  /// Length of the audiobook. Set it before recording audiobook sessions.
  public var manualTotalSeconds: Int?

  public init(
    product: ProductIdentity,
    status: BookStatus? = nil,
    startedReadingAt: Date? = nil,
    finishedReadingAt: Date? = nil,
    rating: Double? = nil,
    review: String? = nil,
    manualTotalPages: Int? = nil,
    manualTotalSeconds: Int? = nil
  ) {
    self.product = product
    self.status = status
    self.startedReadingAt = startedReadingAt
    self.finishedReadingAt = finishedReadingAt
    self.rating = rating
    self.review = review
    self.manualTotalPages = manualTotalPages
    self.manualTotalSeconds = manualTotalSeconds
  }

  enum CodingKeys: String, CodingKey {
    case product
    case status
    case startedReadingAt = "started_reading_at"
    case finishedReadingAt = "finished_reading_at"
    case rating
    case review
    case manualTotalPages = "manual_total_pages"
    case manualTotalSeconds = "manual_total_seconds"
  }
}

/// Omitted fields are unchanged.
public struct BookUpdate: Encodable, Hashable, Sendable {
  public var id: Int
  /// Shelf.
  public var status: BookStatus?
  /// Pass `.clear` to remove it.
  public var startedReadingAt: FieldUpdate<Date>?
  /// Pass `.clear` to remove it.
  public var finishedReadingAt: FieldUpdate<Date>?
  /// 0.25 to 5, in steps of 0.25.
  public var rating: FieldUpdate<Double>?
  public var review: FieldUpdate<String>?
  /// Pages in the paper copy. Set it before recording paper sessions.
  public var manualTotalPages: Int?
  /// Length of the audiobook. Set it before recording audiobook sessions.
  public var manualTotalSeconds: Int?

  public init(
    id: Int,
    status: BookStatus? = nil,
    startedReadingAt: FieldUpdate<Date>? = nil,
    finishedReadingAt: FieldUpdate<Date>? = nil,
    rating: FieldUpdate<Double>? = nil,
    review: FieldUpdate<String>? = nil,
    manualTotalPages: Int? = nil,
    manualTotalSeconds: Int? = nil
  ) {
    self.id = id
    self.status = status
    self.startedReadingAt = startedReadingAt
    self.finishedReadingAt = finishedReadingAt
    self.rating = rating
    self.review = review
    self.manualTotalPages = manualTotalPages
    self.manualTotalSeconds = manualTotalSeconds
  }

  enum CodingKeys: String, CodingKey {
    case id
    case status
    case startedReadingAt = "started_reading_at"
    case finishedReadingAt = "finished_reading_at"
    case rating
    case review
    case manualTotalPages = "manual_total_pages"
    case manualTotalSeconds = "manual_total_seconds"
  }
}

public struct NewUpload: Encodable, Hashable, Sendable {
  /// Must end in `.epub`.
  public var fileName: String
  /// Exact file size in bytes.
  public var size: Int

  public init(
    fileName: String,
    size: Int
  ) {
    self.fileName = fileName
    self.size = size
  }

  enum CodingKeys: String, CodingKey {
    case fileName = "file_name"
    case size
  }
}

public struct UploadCompletion: Encodable, Hashable, Sendable {
  /// Upload id.
  public var id: Int
  /// Shelf. `interested` and `paused` must be turned on in the app.
  public var status: BookStatus?

  public init(
    id: Int,
    status: BookStatus? = nil
  ) {
    self.id = id
    self.status = status
  }

  enum CodingKeys: String, CodingKey {
    case id
    case status
  }
}

public struct DeviceInfo: Encodable, Hashable, Sendable {
  public var model: String?
  public var type: DeviceType?
  public var vendor: String?

  public init(
    model: String? = nil,
    type: DeviceType? = nil,
    vendor: String? = nil
  ) {
    self.model = model
    self.type = type
    self.vendor = vendor
  }

  enum CodingKeys: String, CodingKey {
    case model
    case type
    case vendor
  }
}

/// A finished session. Send the position pair that matches `format`.
public struct NewReadingSession: Encodable, Hashable, Sendable {
  /// Book in the user's library.
  public var bookID: Int
  public var startedAt: Date
  public var endedAt: Date
  public var pausedSeconds: Int?
  /// Decides which pair of position fields is required.
  public var format: ReadingFormat
  /// Required for `ebook`.
  public var percentAtStart: Double?
  /// Required for `ebook`.
  public var percentAtEnd: Double?
  /// Required for `paper`.
  public var pageAtStart: Int?
  /// Required for `paper`.
  public var pageAtEnd: Int?
  /// Required for `audiobook`.
  public var secondsAtStart: Int?
  /// Required for `audiobook`.
  public var secondsAtEnd: Int?
  /// IANA time zone. Defaults to the profile's.
  public var timezone: String?
  public var device: DeviceInfo?
  public var publishToFeed: Bool?

  public init(
    bookID: Int,
    startedAt: Date,
    endedAt: Date,
    format: ReadingFormat,
    pausedSeconds: Int? = nil,
    percentAtStart: Double? = nil,
    percentAtEnd: Double? = nil,
    pageAtStart: Int? = nil,
    pageAtEnd: Int? = nil,
    secondsAtStart: Int? = nil,
    secondsAtEnd: Int? = nil,
    timezone: String? = nil,
    device: DeviceInfo? = nil,
    publishToFeed: Bool? = nil
  ) {
    self.bookID = bookID
    self.startedAt = startedAt
    self.endedAt = endedAt
    self.pausedSeconds = pausedSeconds
    self.format = format
    self.percentAtStart = percentAtStart
    self.percentAtEnd = percentAtEnd
    self.pageAtStart = pageAtStart
    self.pageAtEnd = pageAtEnd
    self.secondsAtStart = secondsAtStart
    self.secondsAtEnd = secondsAtEnd
    self.timezone = timezone
    self.device = device
    self.publishToFeed = publishToFeed
  }

  enum CodingKeys: String, CodingKey {
    case bookID = "book_id"
    case startedAt = "started_at"
    case endedAt = "ended_at"
    case pausedSeconds = "paused_seconds"
    case format
    case percentAtStart = "percent_at_start"
    case percentAtEnd = "percent_at_end"
    case pageAtStart = "page_at_start"
    case pageAtEnd = "page_at_end"
    case secondsAtStart = "seconds_at_start"
    case secondsAtEnd = "seconds_at_end"
    case timezone
    case device
    case publishToFeed = "publish_to_feed"
  }
}

public struct ReadingSessionUpdate: Encodable, Hashable, Sendable {
  public var id: Int
  /// null or an empty string removes it.
  public var caption: FieldUpdate<String>

  public init(
    id: Int,
    caption: FieldUpdate<String>
  ) {
    self.id = id
    self.caption = caption
  }

  enum CodingKeys: String, CodingKey {
    case id
    case caption
  }
}
