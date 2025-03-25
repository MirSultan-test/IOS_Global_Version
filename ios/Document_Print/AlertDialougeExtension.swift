//
//  AlertDialougeExtension.swift
//  Runner
//
//  Created by Tht on 2/8/24.
//

import Foundation
//
//  AlertDialougeExtension.swift
//  Runner
//
//  Created by sang on 8/2/24.
//

import Foundation
import UIKit
extension PDFFullViewController{
    func showLoadingAlert() {
        DispatchQueue.main.async {
            // Dismiss any existing alert before showing a new one
            self.dismissLoadingAlert()

            let alertController = UIAlertController(title: "\(self.languageFile.getNoticeded(forLanguage: self.languageCode!))", message: "\n\n", preferredStyle: .alert)
                                let indicator = UIActivityIndicatorView(style: .medium)
                                indicator.center = CGPoint(x: 135.0, y: 65.5)
                                indicator.color = .gray
                                indicator.startAnimating()
                                alertController.view.addSubview(indicator)
                               self.present(alertController, animated: true, completion: nil)
        }
    }

    // Function to dismiss the loading alert
    func dismissLoadingAlert() {
        DispatchQueue.main.async {
            // Check if alertController is not nil and is currently presented
            if let alertController = self.alertController, alertController.isBeingPresented {
                alertController.dismiss(animated: true, completion: nil)
            }
        }
    }


}
