//
//  APIClient.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//  Updated to match /v1/ask JSON shape: { answer: String, sources: [String] }
//

import Foundation

// MARK: - Errors

enum APIError: LocalizedError {
    case badURL
    case badStatus(code: Int, body: String?)
    case decoding(Error)
    case transport(URLError)
    case other(Error)

    var errorDescription: String? {
        switch self {
        case .badURL:
            return "Invalid API URL."
        case .badStatus(let code, let body):
            return "Server error \(code): \(body ?? "<no body>")"
        case .decoding(let e):
            return "Failed to decode response: \(e.localizedDescription)"
        case .transport(let e):
            return "Network error: \(e.localizedDescription)"
        case .other(let e):
            return e.localizedDescription
        }
    }
}

// MARK: - Request & Response Models

private struct AskRequest: Encodable {
    let message: String
    let k: Int
}

private struct SummarizeRequest: Encodable {
    let text: String
}

struct SummarizeResponse: Decodable {
    let summary: String
}

// MARK: - API Client

final class APIClient {
    let baseURL: URL
    private let session: URLSession
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(baseURL: URL, session: URLSession? = nil) {
        self.baseURL = baseURL
        if let s = session {
            self.session = s
        } else {
            let cfg = URLSessionConfiguration.default
            cfg.timeoutIntervalForRequest = 20
            cfg.timeoutIntervalForResource = 60
            cfg.requestCachePolicy = .useProtocolCachePolicy
            self.session = URLSession(configuration: cfg)
        }
    }

    /// POST /v1/ask → ChatResponse
    func ask(question: String, k: Int = 6) async throws -> ChatResponse {
        let body = AskRequest(message: question, k: k)
        return try await post(path: "v1/ask", body: body)
    }

    /// POST /summarize → SummarizeResponse
    func summarize(text: String) async throws -> SummarizeResponse {
        let body = SummarizeRequest(text: text)
        return try await post(path: "summarize", body: body)
    }

    // Core POST helper
    private func post<T: Decodable, B: Encodable>(path: String, body: B) async throws -> T {
        guard let url = URL(string: path, relativeTo: baseURL) else {
            throw APIError.badURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode) else {
                let snippet = String(data: data, encoding: .utf8)
                throw APIError.badStatus(
                    code: (response as? HTTPURLResponse)?.statusCode ?? -1,
                    body: snippet
                )
            }
            return try decoder.decode(T.self, from: data)
        } catch let urlErr as URLError {
            throw APIError.transport(urlErr)
        } catch let decErr as DecodingError {
            throw APIError.decoding(decErr)
        } catch {
            throw APIError.other(error)
        }
    }
}
