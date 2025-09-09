//
//  Blevariable.swift
//  Runner
//
//  Created by sang on 30/6/24.
//

import Foundation
import  CoreBluetooth


class Blevariable{
    var centralManager: CBCentralManager!
    var discoveredPeripherals: [CBPeripheral] = []
    var peripheral:CBPeripheral!
    var languageCode:String?
    var isMyPeripheralConected = false
    var writeCharacteristic : CBCharacteristic!
    var readCharacteristic : CBCharacteristic!
    var selectedOption: String? = "128"
    var alertController: UIAlertController!
     var activityIndicator: UIActivityIndicatorView!
    var allpdfimages: [Data] = []
    var currentIndex = 0
    var isChecked_plus = false
    var isChecked = false
    var timer: Timer?
    var previousStatus: String?
    let hexColor = "#004368"
    let serviceUUID = CBUUID(string: "49535343-FE7D-4AE5-8FA9-9FAFD205E455".uppercased())
    let characteristicUUID = CBUUID(string: "49535343-8841-43F4-A8D4-ECBE34729BB3")
    let service333 = "49535343-FE7D-4AE5-8FA9-9FAFD205E455".uppercased()
    let  char  = "49535343-8841-43F4-A8D4-ECBE34729BB3"
}
