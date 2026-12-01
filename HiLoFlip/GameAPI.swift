//
//  GameAPI.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 12/1/26.
//

import Foundation

struct GameAPI {
    static let semesterTag = "2026FA"

    private let baseURL = URL(string: "https://gameapi.drjdelano.com/hiloflip")!
    private let apiKey = "ce854fef1f7bf5eb1d43f8bec6735d7773caa68d1f7e0097353c46c78d2dc813"

    func get<Response: Decodable>(_ path: String, query: [URLQueryItem] = [],
                                  playerToken: String = "") async throws -> Response {
        var url = baseURL.appending(path: path)
        if !query.isEmpty {
            url.append(queryItems: query)
        }
        return try await send(makeRequest(url: url, playerToken: playerToken))
    }

    func post<Response: Decodable>(_ path: String, body: some Encodable,
                                   playerToken: String = "") async throws -> Response {
        var request = makeRequest(url: baseURL.appending(path: path), playerToken: playerToken)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        return try await send(request)
    }

    private func makeRequest(url: URL, playerToken: String) -> URLRequest {
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "X-Api-Key")
        if !playerToken.isEmpty {
            request.setValue(playerToken, forHTTPHeaderField: "X-Player-Token")
        }
        return request
    }

    private func send<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            print("GameAPI error. Raw response: \(String(decoding: data, as: UTF8.self))")
            throw URLError(.badServerResponse)
        }
        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            print("Decoding failed. Raw response: \(String(decoding: data, as: UTF8.self))")
            throw error
        }
    }
}
