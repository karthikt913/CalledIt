import Foundation

// APIClient.swift
//
// A reusable helper for calling web APIs that answer with JSON.
// Add this file to any project. You do not need to change anything inside it.

// The things that can go wrong, each with a message a person can read.
enum APIError: LocalizedError {
    case invalidURL(String)
    case notAWebResponse
    case badStatus(code: Int, body: String)
    case jsonDoesNotMatch(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL(let urlString):
            return "\"\(urlString)\" is not a complete web address. It should begin with https://"
        case .notAWebResponse:
            return "The answer did not come from a web server."
        case .badStatus(let code, let body):
            var meaning = "The API refused the request."
            switch code {
            case 400:
                meaning = "The API did not understand the request. Check the query items or the JSON you sent."
            case 401, 403:
                meaning = "The API did not accept your key, token, or password."
            case 404:
                meaning = "Nothing was found at that web address. Check the spelling of the URL."
            case 429:
                meaning = "Too many requests. Wait before trying again."
            case 500...599:
                meaning = "The API's server had a problem. Try again later."
            default:
                break
            }
            return "Status code \(code). \(meaning) The API said: \(body)"
        case .jsonDoesNotMatch(let message):
            return message
        }
    }
}

// An enum with no cases: a named place to keep these functions together, the same idea as enum Secrets.
enum APIClient {

    // GET the JSON at a web address and decode it into the type you ask for.
    static func fetch<T: Decodable>(
        _ type: T.Type,
        from urlString: String,
        queryItems: [String: String] = [:],
        headers: [String: String] = [:]
    ) async throws -> T {
        let request = try makeRequest(urlString, method: "GET", queryItems: queryItems, headers: headers)
        let data = try await perform(request)
        return try decode(type, from: data)
    }

    // Send a Codable value to an API as JSON, and decode the JSON it answers with.
    static func send<Body: Encodable, T: Decodable>(
        _ body: Body,
        to urlString: String,
        method: String = "POST",
        queryItems: [String: String] = [:],
        headers: [String: String] = [:],
        expecting type: T.Type
    ) async throws -> T {
        var request = try makeRequest(urlString, method: method, queryItems: queryItems, headers: headers)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        let data = try await perform(request)
        return try decode(type, from: data)
    }

    // For an API that wants a user name and password sent with every request ("HTTP Basic" sign-in).
    static func basicAuthorization(username: String, password: String) -> String {
        let encoded = Data("\(username):\(password)".utf8).base64EncodedString()
        return "Basic \(encoded)"
    }

    // ---- The three steps every call shares ----

    // Step 1: build the request. A request is the web address plus any query items and headers.
    private static func makeRequest(
        _ urlString: String,
        method: String,
        queryItems: [String: String],
        headers: [String: String]
    ) throws -> URLRequest {
        guard var components = URLComponents(string: urlString) else {
            throw APIError.invalidURL(urlString)
        }
        if !queryItems.isEmpty {
            var items = components.queryItems ?? []
            for name in queryItems.keys.sorted() {
                items.append(URLQueryItem(name: name, value: queryItems[name]))
            }
            components.queryItems = items
        }
        guard let url = components.url, components.host != nil else {
            throw APIError.invalidURL(urlString)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        for (name, value) in headers {
            request.setValue(value, forHTTPHeaderField: name)
        }
        return request
    }

    // Step 2: send the request, wait for the answer, and check that the server said "success."
    private static func perform(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.notAWebResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            let body = String(decoding: data.prefix(300), as: UTF8.self)
            throw APIError.badStatus(code: httpResponse.statusCode, body: body)
        }
        return data
    }

    // Step 3: decode the JSON into the type that was asked for.
    private static func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch let error as DecodingError {
            throw APIError.jsonDoesNotMatch(describe(error, typeName: "\(type)"))
        }
    }

    private static func describe(_ error: DecodingError, typeName: String) -> String {
        switch error {
        case .keyNotFound(let key, let context):
            return "The JSON does not match \(typeName). There is no key named \"\(key.stringValue)\"\(location(context.codingPath)). Check that property's spelling and capital letters, or make it an optional if the key is sometimes missing."
        case .valueNotFound(_, let context):
            return "The JSON does not match \(typeName). The value\(location(context.codingPath)) is null. Make that property an optional by adding ? to its type."
        case .typeMismatch(_, let context):
            return "The JSON does not match \(typeName). The value\(location(context.codingPath)) is a different type than the property. \(context.debugDescription)"
        case .dataCorrupted(let context):
            return "The API's answer could not be read as \(typeName). The problem is\(location(context.codingPath)). \(context.debugDescription)"
        @unknown default:
            return "Could not decode \(typeName). \(error.localizedDescription)"
        }
    }

    // Says where in the JSON the problem is, for example: at sprites > other > official-artwork
    private static func location(_ codingPath: [any CodingKey]) -> String {
        if codingPath.isEmpty {
            return " at the top level of the JSON"
        }
        var names: [String] = []
        for key in codingPath {
            names.append(key.stringValue)
        }
        return " at " + names.joined(separator: " > ")
    }
}
