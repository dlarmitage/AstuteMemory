//
//  ChatCompletionsClient.swift
//  AstuteMemory
//
//  Lightweight REST client for OpenAI's Chat Completions API.
//  Used for summarization, title generation, and other text tasks.
//

import Foundation

public enum ChatCompletionsClient {

    // MARK: - Public Types

    public struct Message: Codable, Sendable {
        public let role: String
        public let content: String

        public init(role: String, content: String) {
            self.role = role
            self.content = content
        }
    }

    public enum ChatCompletionsError: LocalizedError, Sendable {
        case requestFailed(statusCode: Int)
        case emptyResponse

        public var errorDescription: String? {
            switch self {
            case .requestFailed(let code):
                return "Chat API request failed (HTTP \(code))"
            case .emptyResponse:
                return "Chat API returned empty response"
            }
        }
    }

    // MARK: - Public API

    /// Sends a chat completion request and returns the assistant's response text.
    ///
    /// - Parameters:
    ///   - apiKey: OpenAI API key.
    ///   - messages: The conversation messages to send.
    ///   - model: The model to use (default: gpt-4o-mini).
    ///   - maxTokens: Maximum tokens in the response.
    ///   - temperature: Sampling temperature (0.0–2.0).
    /// - Returns: The assistant's response content.
    public static func complete(
        apiKey: String,
        messages: [Message],
        model: String = "gpt-4o-mini",
        maxTokens: Int = 300,
        temperature: Double = 0.7
    ) async throws -> String {
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = RequestBody(
            model: model,
            messages: messages,
            max_tokens: maxTokens,
            temperature: temperature
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            throw ChatCompletionsError.requestFailed(statusCode: statusCode)
        }

        let decoded = try JSONDecoder().decode(ResponseBody.self, from: data)
        guard let content = decoded.choices.first?.message.content else {
            throw ChatCompletionsError.emptyResponse
        }
        return content
    }

    // MARK: - Private Types

    private struct RequestBody: Codable {
        let model: String
        let messages: [Message]
        let max_tokens: Int
        let temperature: Double
    }

    private struct ResponseBody: Codable {
        struct Choice: Codable {
            struct Message: Codable {
                let content: String
            }
            let message: Message
        }
        let choices: [Choice]
    }
}
