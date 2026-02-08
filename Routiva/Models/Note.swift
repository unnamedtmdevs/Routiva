//
//  Note.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation

struct GeoNote: Identifiable, Codable {
    let id: UUID
    var title: String
    var content: String
    var coordinate: Coordinate
    var createdDate: Date
    var imageName: String?
    var category: String
    var color: String
    
    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        coordinate: Coordinate,
        createdDate: Date = Date(),
        imageName: String? = nil,
        category: String = "Personal",
        color: String = "Primary"
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.coordinate = coordinate
        self.createdDate = createdDate
        self.imageName = imageName
        self.category = category
        self.color = color
    }
}
