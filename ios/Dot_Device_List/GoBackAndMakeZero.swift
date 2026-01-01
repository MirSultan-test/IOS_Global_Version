//
//  GoBackAndMakeZero .swift
//  Runner
//
//  Created by sang on 30/6/24.
//

import Foundation
import UIKit

extension DotDeviceListController {
    func makezero(){
        self.deviceListVeriable.checkingapilist.removeAll()
    }
    func dismisscreen()
    {
        self.dismiss(animated: true, completion: nil)
    }
    override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
        }
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
        }
        
        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
        }
        
        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            makezero()
        }
 
}
