//
//  ChatResponse.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import Foundation

struct ChatResponse: Codable, Equatable, Sendable {
    let answer: String
    let sources: [String]

    init(answer: String, sources: [String]) {
        self.answer = answer
        self.sources = sources
    }
}

#if DEBUG
extension ChatResponse {
    static let placeholder = ChatResponse(
        answer: "Total sales in Henderson, Kentucky: $15,661.01",
        sources: ["Firestore: sample_superstore (where city='Henderson', state='Kentucky')"]
    )
}
#endif
