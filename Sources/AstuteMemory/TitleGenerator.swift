//
//  TitleGenerator.swift
//  AstuteMemory
//
//  Generates a short, descriptive title for a conversation via Chat Completions.
//

import Foundation

public enum TitleGenerator {

    /// Generates a 3-6 word title for a conversation.
    ///
    /// Uses only the first few messages to keep the request small and fast.
    ///
    /// - Parameters:
    ///   - messages: The conversation messages (first ~6 will be used).
    ///   - apiKey: OpenAI API key.
    /// - Returns: A short title string.
    public static func generateTitle(
        messages: [any MessageSnapshot],
        apiKey: String
    ) async throws -> String {
        let earlyMessages = Array(
            messages
                .sorted { $0.timestamp < $1.timestamp }
                .prefix(6)
        )
        let transcript = TranscriptFormatter.format(messages: earlyMessages)

        let chatMessages: [ChatCompletionsClient.Message] = [
            .init(role: "system", content: """
                Generate a short, descriptive title (3-6 words) for this conversation. \
                Return ONLY the title, no quotes, no punctuation at the end, no explanation.
                """),
            .init(role: "user", content: transcript)
        ]

        let title = try await ChatCompletionsClient.complete(
            apiKey: apiKey,
            messages: chatMessages,
            maxTokens: 20,
            temperature: 0.5
        )

        return title.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
