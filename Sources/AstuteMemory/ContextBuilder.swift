//
//  ContextBuilder.swift
//  AstuteMemory
//
//  Builds system instructions that include memory from past conversations
//  and context from the current conversation (for resume scenarios).
//  This is a pure function — no async, no API calls, no side effects.
//

import Foundation

public enum ContextBuilder {

    /// Builds system instructions enriched with conversation memory.
    ///
    /// - Parameters:
    ///   - baseInstructions: The AI's core persona / system prompt.
    ///   - currentMessages: Messages from the current conversation (for resume context).
    ///   - pastConversations: Other conversations with summaries (for cross-session memory).
    ///   - maxPastSummaries: Maximum number of past conversation summaries to include.
    ///   - maxCurrentMessages: Maximum number of recent messages from the current conversation.
    /// - Returns: A combined instructions string ready for the Realtime API.
    public static func buildInstructions(
        baseInstructions: String,
        currentMessages: [any MessageSnapshot] = [],
        pastConversations: [any ConversationSnapshot] = [],
        maxPastSummaries: Int = 5,
        maxCurrentMessages: Int = 20
    ) -> String {
        var instructions = baseInstructions

        // Cross-session memory: summaries from past conversations
        let summaries = pastConversations
            .filter { $0.summary != nil }
            .sorted { $0.timestamp > $1.timestamp }
            .prefix(maxPastSummaries)

        if !summaries.isEmpty {
            instructions += "\n\n## Memory from Past Conversations\n"
            instructions += "You have spoken with this user before. "
            instructions += "Here are summaries of recent conversations:\n"

            for conv in summaries {
                let dateStr = conv.timestamp.formatted(.dateTime.month().day())
                instructions += "[\(dateStr)] \(conv.title): \(conv.summary!)\n"
            }

            instructions += "Use this context naturally — reference past topics only when relevant, never recite summaries."
        }

        // Current conversation context (for resume after mic pause)
        let sorted = currentMessages
            .sorted { $0.timestamp < $1.timestamp }
        let recent = sorted.suffix(maxCurrentMessages)

        if !recent.isEmpty {
            let transcript = TranscriptFormatter.format(messages: Array(recent))
            instructions += "\n\n## Current Conversation Context\n"
            instructions += "This conversation was paused and resumed. "
            instructions += "Here is what was discussed so far:\n"
            instructions += transcript
            instructions += "\nContinue naturally from where you left off."
        }

        return instructions
    }
}
