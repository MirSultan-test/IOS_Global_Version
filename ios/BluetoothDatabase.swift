//
//  BluetoothDatabase.swift
//  Runner
//
//  Created by Tht on 1/20/24.
//

import Foundation
//
//  BluetoothDatabase.swift
//  Runner
//
//  Created by sang on 12/11/23.
//

import CoreBluetooth

class BluetoothUserDefaults {
    static let shared = BluetoothUserDefaults()

    private let peripheralsKey = "savedPeripherals"

    private init() {}

    func savePeripheral(_ peripheral: CBPeripheral) {
        var savedPeripherals = getSavedPeripherals()

        let peripheralDict: [String: Any] = [
            "identifier": peripheral.identifier.uuidString,
            "name": peripheral.name ?? "",
            "mtu": peripheral.maximumWriteValueLength(for: .withoutResponse),
            "state": peripheral.state.rawValue
        ]

        savedPeripherals.append(peripheralDict)
        UserDefaults.standard.set(savedPeripherals, forKey: peripheralsKey)
    }

    func getSavedPeripherals() -> [[String: Any]] {
        return UserDefaults.standard.array(forKey: peripheralsKey) as? [[String: Any]] ?? []
    }
}
