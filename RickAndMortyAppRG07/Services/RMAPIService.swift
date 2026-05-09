//
//  RMAPIService.swift
//  RickAndMortyAppRG07
//
//  Created by Reginald Grant on 5/6/26.
//

import Foundation

enum RMAPIError: Error {
    case invalidUrl
    case requestFailed
    case invalidResponse
    case badStatusCode(Int)
    case noResults
    case decodingFailed
}

class RMAPIService {
    private let baseURL: String = "https://rickandmortyapi.com/api"

    func fetchCharacter(page: Int, name: String?) async throws -> RMResponse {
        try await fetchCharacters(page: page, name: name)
    }

    func fetchCharacters(page: Int, name: String?) async throws -> CharacterResponse {
        try await fetch(resource: .characters, page: page, name: name, as: CharacterResponse.self)
    }

    func fetchEpisodes(page: Int, name: String?) async throws -> EpisodeResponse {
        try await fetch(resource: .episodes, page: page, name: name, as: EpisodeResponse.self)
    }

    func fetchLocations(page: Int, name: String?) async throws -> LocationResponse {
        try await fetch(resource: .locations, page: page, name: name, as: LocationResponse.self)
    }

    private func fetch<Response: Decodable>(
        resource: RMResource,
        page: Int,
        name: String?,
        as responseType: Response.Type
    ) async throws -> Response {
        guard var components = URLComponents(string: baseURL + "/" + resource.apiPath()) else {
            throw RMAPIError.invalidUrl
        }

        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: String(page))
        ]

        if let name, name.isEmpty == false {
            queryItems.append(URLQueryItem(name: "name", value: name))
        }

        components.queryItems = queryItems

        guard let url = components.url else {
            throw RMAPIError.invalidUrl
        }

        let dataAndResponse: (Data, URLResponse)

        do {
            dataAndResponse = try await URLSession.shared.data(from: url)
        } catch {
            throw RMAPIError.requestFailed
        }

        let data = dataAndResponse.0
        let response = dataAndResponse.1

        guard let httpResponse = response as? HTTPURLResponse else {
            throw RMAPIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200:
            break
        case 404:
            throw RMAPIError.noResults
        default:
            throw RMAPIError.badStatusCode(httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(responseType, from: data)
        } catch {
            throw RMAPIError.decodingFailed
        }
    }
}
