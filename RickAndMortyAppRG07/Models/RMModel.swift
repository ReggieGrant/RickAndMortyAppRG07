//
//  RMModel.swift
//  RickAndMortyAppRG07
//
//  Created by Reginald Grant on 5/6/26.
//

import Foundation

struct RMResponse: Codable {
    var info: PageInfo
    var results: [RMCharacter]
}

typealias CharacterResponse = RMResponse

struct EpisodeResponse: Codable {
    var info: PageInfo
    var results: [RMEpisode]
}

struct LocationResponse: Codable {
    var info: PageInfo
    var results: [RMLocation]
}

struct PageInfo: Codable {
    var count: Int
    var pages: Int
    var next: String?
    var prev: String?
}

struct RMCharacter: Codable, Identifiable {
    var id: Int
    var name: String
    var status: String
    var species: String
    var type: String
    var gender: String
    var origin: RMPlace
    var location: RMPlace
    var image: String
}

struct RMEpisode: Codable, Identifiable {
    var id: Int
    var name: String
    var air_date: String
    var episode: String
}

struct RMLocation: Codable, Identifiable {
    var id: Int
    var name: String
    var type: String
    var dimension: String
}

struct RMPlace: Codable {
    var name: String
    var url: String
}
