//
//  NotificationManager.swift
//  BatterySync
//
//  Created by Jannik Klein on 08.12.25.
//
import AppKit
import UserNotifications

class NotificationManager {
    
    static var shared = NotificationManager()
    
    func sendLocalNotification(title: String, subtitle: String? = nil, body: String, delay: TimeInterval = 1.0) {
        
        // 1. Create the Notification Content
        let content = UNMutableNotificationContent()
        content.title = title
        content.subtitle = subtitle ?? ""
        content.body = body
        content.sound = UNNotificationSound.default
        // Optional: Set a badge count
        content.badge = 1
        
        // 2. Define the Trigger (Time-based)
        // Here we use a UNTimeIntervalNotificationTrigger to fire the notification after a short delay.
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        
        // 3. Create the Request
        // Use a unique identifier for the request (needed for updating/cancelling)
        let identifier = UUID().uuidString
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        // 4. Schedule the Notification
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            } else {
                print("Notification scheduled successfully with ID: \(identifier)")
            }
        }
    }
}


