//
//  StoredInLocalDatabaseModel.swift
//  Runner
//
//  Created by sang on 30/11/24.
//

import Foundation
class StoredInLocalDatabaseModel: Codable, Hashable {
    let BLE_name: String
    let maxHeight: Int
    let maxWidth: Int
    let command: String
    var sliderImageMark: String

    init(BLE_name: String, maxHeight: Int, maxWidth: Int, command: String, sliderImageMark: String) {
        self.BLE_name = BLE_name
        self.maxHeight = maxHeight
        self.maxWidth = maxWidth
        self.command = command
        self.sliderImageMark = sliderImageMark
    }

    // Required for Hashable conformance if using in Set
    static func == (lhs: StoredInLocalDatabaseModel, rhs: StoredInLocalDatabaseModel) -> Bool {
        return lhs.BLE_name == rhs.BLE_name &&
               lhs.maxHeight == rhs.maxHeight &&
               lhs.maxWidth == rhs.maxWidth &&
               lhs.command == rhs.command &&
               lhs.sliderImageMark == rhs.sliderImageMark
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(BLE_name)
        hasher.combine(maxHeight)
        hasher.combine(maxWidth)
        hasher.combine(command)
        hasher.combine(sliderImageMark)
    }

    // Convert to dictionary if needed for other use cases
    func toDictionary() -> [String: Any] {
        return [
            "BLE_name": BLE_name,
            "maxHeight": maxHeight,
            "maxWidth": maxWidth,
            "command": command,
            "sliderImageMark": sliderImageMark
        ]
    }
}
