//
//  Veriable.swift
//  Runner
//
//  Created by sang on 30/6/24.
//

import Foundation
import UIKit


class DeviceListVeriable {
    struct DeviceInfo {
        let wifiName: String
        let wifiUUID: String
        let wifiID: String
        let ipAddress: String
        let macAddress: String
        let deviceModel: String
    }

    
     var checkingapilist = [String]()
    var languageCode:String?
    var deviceList: [DeviceInfo] = []
    var defaultHeightList = [String]()
    var alertController: UIAlertController!
     var activityIndicator: UIActivityIndicatorView!
    var modelNoList = [String]()
    
}
