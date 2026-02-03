//
//  Session.swift
//  VidSage
//
//  Created on 2026-02-03
//

import Foundation
import SwiftUI

struct Session: Identifiable, Codable {
    let id: UUID
    var title: String
    var iconName: String
    var coverColor: Color
    var pages: [NotePage]
    var videoURL: URL?
    var createdAt: Date
    var lastModified: Date
    
    init(id: UUID = UUID(), title: String, iconName: String = "book.fill", coverColor: Color = .purple) {
        self.id = id
        self.title = title
        self.iconName = iconName
        self.coverColor = coverColor
        self.pages = [NotePage()]
        self.videoURL = nil
        self.createdAt = Date()
        self.lastModified = Date()
    }
    
    enum CodingKeys: String, CodingKey {
        case id, title, iconName, pages, videoURL, createdAt, lastModified
        case coverColorRed, coverColorGreen, coverColorBlue, coverColorOpacity
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        iconName = try container.decode(String.self, forKey: .iconName)
        pages = try container.decode([NotePage].self, forKey: .pages)
        videoURL = try container.decodeIfPresent(URL.self, forKey: .videoURL)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        lastModified = try container.decode(Date.self, forKey: .lastModified)
        
        let red = try container.decode(Double.self, forKey: .coverColorRed)
        let green = try container.decode(Double.self, forKey: .coverColorGreen)
        let blue = try container.decode(Double.self, forKey: .coverColorBlue)
        let opacity = try container.decode(Double.self, forKey: .coverColorOpacity)
        coverColor = Color(red: red, green: green, blue: blue, opacity: opacity)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(iconName, forKey: .iconName)
        try container.encode(pages, forKey: .pages)
        try container.encodeIfPresent(videoURL, forKey: .videoURL)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(lastModified, forKey: .lastModified)
        
        let uiColor = UIColor(coverColor)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        try container.encode(Double(red), forKey: .coverColorRed)
        try container.encode(Double(green), forKey: .coverColorGreen)
        try container.encode(Double(blue), forKey: .coverColorBlue)
        try container.encode(Double(alpha), forKey: .coverColorOpacity)
    }
}

struct NotePage: Identifiable, Codable {
    let id: UUID
    var canvasData: Data?
    var snapshots: [VideoSnapshot]
    var textNotes: String
    var createdAt: Date
    
    init(id: UUID = UUID()) {
        self.id = id
        self.canvasData = nil
        self.snapshots = []
        self.textNotes = ""
        self.createdAt = Date()
    }
}

struct VideoSnapshot: Identifiable, Codable {
    let id: UUID
    var imageData: Data
    var timestamp: Double
    var position: CGPoint
    var annotation: String
    var rotation: Double
    
    init(id: UUID = UUID(), imageData: Data, timestamp: Double, position: CGPoint = .zero, annotation: String = "", rotation: Double = 0) {
        self.id = id
        self.imageData = imageData
        self.timestamp = timestamp
        self.position = position
        self.annotation = annotation
        self.rotation = rotation
    }
}
