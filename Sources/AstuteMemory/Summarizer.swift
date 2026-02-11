//
//  Summarizer.swift
//  AstuteMemory
//
//  Generates a concise summary of a conversation via Chat Completions.
//

import Foundation

public enum Summarizer {

    /// Generates a 2-3 sentence summary of a conversation.
    ///
    /// - Parameters:
    ///   - messages: The conversation messages to summarize.
    ///   - apiKey: OpenAI API key.
    /// - Returns: A concise summary string.
    public static func summarize(
        messages: [any MessageSnapshot],
        apiKey: String
    ) async throws -> String {
        let transcript = TranscriptFormatter.format(messages: messages)

        let chatMessages: [ChatCompletionsClient.Message] = [
            .init(role: "system", content: """
                Summarize the following voice conversation in 2-3 sentences. \
                Focus on the key topics discussed, any decisions made, and important \
                information exchanged. Be factual and concise.
                """),
            .init(role: "user", content: transcript)
        ]

        return try await ChatCompletionsClient.complete(
            apiKey: apiKey,
            messages: chatMessages,
            maxTokens: 200,
            temperature: 0.3
        )
    }
}
