//
//  TranscriptFormatter.swift
//  AstuteMemory
//
//  Internal helper that formats messages into a plain-text transcript.
//

import Foundation

enum TranscriptFormatter {

    /// Formats messages into a "User: ... / Assistant: ..." transcript string.
    /// Messages are sorted by timestamp before formatting.
    static func format(messages: [any MessageSnapshot]) -> String {
        messages
            .sorted { $0.timestamp < $1.timestamp }
            .map { msg in
                let label = msg.role == "user" ? "User" : "Assistant"
                return "\(label): \(msg.content)"
            }
            .joined(separator: "\n")
    }
}
