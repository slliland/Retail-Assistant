//
//  AskResponse.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import Foundation

struct AskResponse: Codable, Equatable, Sendable {
    let answer: String
    let route: String          // e.g. "reports", "eits", "ensemble", "reports-fallback"
    let sources: [String]
    let k: Int

    init(answer: String, route: String, sources: [String], k: Int) {
        self.answer = answer
        self.route = route
        self.sources = sources
        self.k = k
    }
}

#if DEBUG
extension AskResponse {
    static let placeholder = AskResponse(
        answer: "Sales held flat MoM; consumers remain price-sensitive.\n\nSources:\n[1] reports/abc123",
        route: "reports",
        sources: ["reports/abc123", "reports/def456"],
        k: 6
    )
}
#endif
