//
//  NotificationCenterForRoom.swift
//  Runner
//
//  Created by Tht on 5/5/24.
//

import Foundation
//
//  PushNotificationExtenisons.swift
//  Runner
//
//  Created by sang on 25/3/24.
//

import Foundation
import UIKit
import UserNotifications
extension PDFBufferCompleteController{
    func take_permission()
    {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
            } else {
            }
        }
    }
    
    func startPrintingNotification111(message: String!, title:String){
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = message
                content.sound = UNNotificationSound.default
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
                let request = UNNotificationRequest(identifier: "BackgroundTaskNotification", content: content, trigger: trigger)
                UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }
    func startPrintingNotification(message: String!, title:String){
        DispatchQueue.main.async {
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = message
                content.sound = UNNotificationSound.default
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
                let request = UNNotificationRequest(identifier: "BackgroundTaskNotification", content: content, trigger: trigger)
                UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
        }
    }
    func trackingPrintingNumber(message: String!, title:String, totalamountprint : Int!,currentprinting : Int!) {
        DispatchQueue.global().async {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = "\(message!): \(currentprinting!)/\(totalamountprint!)"
            content.sound = UNNotificationSound.default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error.localizedDescription)")
                } else {
                    print("Notification scheduled successfully")
                }
            }
        }
    }
    func startPrintingNotificationKKKK(message: String, title: String) {
        DispatchQueue.global().async {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = message
            content.sound = UNNotificationSound.default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request) { error in
                if let error = error {
                    print("Error scheduling notification: \(error.localizedDescription)")
                } else {
                    print("Notification scheduled successfully")
                }
            }
        }
    }
  
    func successprintNotificaton(message: String!, title:String){
        DispatchQueue.main.async {
            let content = UNMutableNotificationContent()
                content.title = title
                content.body = message
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
                let request = UNNotificationRequest(identifier: "BackgroundTaskNotification", content: content, trigger: trigger)
                UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
        }
    }
}
