//
//  ContextBuilderTests.swift
//  AstuteMemoryTests
//

import Testing
import Foundation
@testable import AstuteMemory

// MARK: - Test Doubles

struct TestMessage: MessageSnapshot {
    let role: String
    let content: String
    let timestamp: Date
}

struct TestConversation: ConversationSnapshot {
    let title: String
    let summary: String?
    let timestamp: Date
}

// MARK: - Tests

@Suite("ContextBuilder")
struct ContextBuilderTests {

    let base = "You are a helpful assistant."

    @Test("Returns base instructions when no context is provided")
    func baseOnly() {
        let result = ContextBuilder.buildInstructions(baseInstructions: base)
        #expect(result == base)
    }

    @Test("Returns base instructions when conversations have no summaries")
    func noSummaries() {
        let convs = [
            TestConversation(title: "Chat 1", summary: nil, timestamp: Date()),
            TestConversation(title: "Chat 2", summary: nil, timestamp: Date()),
        ]
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            pastConversations: convs
        )
        #expect(result == base)
    }

    @Test("Includes past conversation summaries")
    func pastSummaries() {
        let convs = [
            TestConversation(
                title: "Weather Chat",
                summary: "Discussed the weather forecast for the week.",
                timestamp: Date()
            ),
        ]
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            pastConversations: convs
        )
        #expect(result.contains("Memory from Past Conversations"))
        #expect(result.contains("Weather Chat"))
        #expect(result.contains("Discussed the weather forecast"))
        #expect(result.hasPrefix(base))
    }

    @Test("Limits past summaries to maxPastSummaries")
    func summaryLimit() {
        let convs = (0..<10).map { i in
            TestConversation(
                title: "Chat \(i)",
                summary: "Summary \(i)",
                timestamp: Date().addingTimeInterval(Double(i) * -3600)
            )
        }
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            pastConversations: convs,
            maxPastSummaries: 3
        )
        // Should only include the 3 most recent (highest timestamp)
        #expect(result.contains("Summary 0"))
        #expect(result.contains("Summary 1"))
        #expect(result.contains("Summary 2"))
        #expect(!result.contains("Summary 5"))
    }

    @Test("Orders past summaries by most recent first")
    func summaryOrdering() {
        let older = TestConversation(
            title: "Old Chat",
            summary: "Old summary",
            timestamp: Date().addingTimeInterval(-7200)
        )
        let newer = TestConversation(
            title: "New Chat",
            summary: "New summary",
            timestamp: Date()
        )
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            pastConversations: [older, newer]
        )
        let newRange = result.range(of: "New Chat")!
        let oldRange = result.range(of: "Old Chat")!
        #expect(newRange.lowerBound < oldRange.lowerBound)
    }

    @Test("Includes current conversation messages for resume context")
    func currentContext() {
        let messages = [
            TestMessage(role: "user", content: "Hello", timestamp: Date().addingTimeInterval(-60)),
            TestMessage(role: "assistant", content: "Hi there!", timestamp: Date()),
        ]
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            currentMessages: messages
        )
        #expect(result.contains("Current Conversation Context"))
        #expect(result.contains("User: Hello"))
        #expect(result.contains("Assistant: Hi there!"))
        #expect(result.contains("Continue naturally"))
    }

    @Test("Limits current messages to maxCurrentMessages")
    func messageLimit() {
        let messages = (0..<30).map { i in
            TestMessage(
                role: i % 2 == 0 ? "user" : "assistant",
                content: "Message \(i)",
                timestamp: Date().addingTimeInterval(Double(i))
            )
        }
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            currentMessages: messages,
            maxCurrentMessages: 5
        )
        // Should include the last 5 messages (25-29)
        #expect(result.contains("Message 29"))
        #expect(result.contains("Message 25"))
        #expect(!result.contains("Message 10"))
    }

    @Test("Sorts current messages by timestamp")
    func messageOrdering() {
        let messages = [
            TestMessage(role: "assistant", content: "Second", timestamp: Date()),
            TestMessage(role: "user", content: "First", timestamp: Date().addingTimeInterval(-60)),
        ]
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            currentMessages: messages
        )
        let firstRange = result.range(of: "User: First")!
        let secondRange = result.range(of: "Assistant: Second")!
        #expect(firstRange.lowerBound < secondRange.lowerBound)
    }

    @Test("Combines past summaries and current context")
    func combined() {
        let convs = [
            TestConversation(
                title: "Prior Chat",
                summary: "Talked about Swift packages.",
                timestamp: Date().addingTimeInterval(-3600)
            ),
        ]
        let messages = [
            TestMessage(role: "user", content: "Let's continue", timestamp: Date()),
        ]
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            currentMessages: messages,
            pastConversations: convs
        )
        #expect(result.contains("Memory from Past Conversations"))
        #expect(result.contains("Current Conversation Context"))
        #expect(result.hasPrefix(base))
    }

    @Test("Empty messages array produces no current context section")
    func emptyMessages() {
        let result = ContextBuilder.buildInstructions(
            baseInstructions: base,
            currentMessages: []
        )
        #expect(!result.contains("Current Conversation Context"))
    }
}
