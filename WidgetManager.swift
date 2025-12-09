//
//  WidgetManager.swift
//  BatterySync
//
//  Created by Jannik Klein on 05.12.25.
//

import SwiftUI
import WidgetKit

class WidgetManager {
    static var shared = WidgetManager()
    
    /// Set a new device list  in the userDefaults and reload the widgets
    func sendUpdateToAllWidgets(jsonString: String) {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            print("Saving device list for widgets...")
            userDefaults.set(jsonString, forKey: Globals.DEVICE_LIST_KEY)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    /// Set this macbooks batterty information in the userDefaults and reload the widgets
    func sendOwnBatteryUpdateToAllWidgets(jsonString: String) {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            userDefaults.set(jsonString, forKey: Globals.OWN_DEVICE_KEY)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
