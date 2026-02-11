//
//  Types.swift
//  AstuteMemory
//
//  Protocols that consuming apps conform their data models to.
//  This keeps the package free of SwiftData or any persistence framework.
//

import Foundation

/// A snapshot of a single message in a conversation.
public protocol MessageSnapshot {
    /// The role of the message sender: "user" or "assistant".
    var role: String { get }
    /// The text content of the message.
    var content: String { get }
    /// When the message was created.
    var timestamp: Date { get }
}

/// A snapshot of a conversation with optional summary metadata.
public protocol ConversationSnapshot {
    /// The conversation's display title.
    var title: String { get }
    /// An AI-generated summary, if available.
    var summary: String? { get }
    /// When the conversation was created.
    var timestamp: Date { get }
}
