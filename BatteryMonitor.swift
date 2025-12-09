//
//  BatteryMonitor.swift
//  BatterySync
//
//  Created by Jannik Klein on 05.12.25.
//

import SwiftUI

class BatteryMonitor {
    private var lastBatteryState : BatteryStatus? = nil
    
    func monitor() {
        let batteryState = BatteryManager.shared.getBatteryStatus()
        if (batteryState.valid) {
            if ( self.lastBatteryState == nil ||
                (batteryState.chargingStatus != self.lastBatteryState!.chargingStatus
                || batteryState.level != self.lastBatteryState!.level
                || batteryState.isPluggedIn != self.lastBatteryState!.isPluggedIn)
            ) {
                // We need to post the new state to the server.
                if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
                    if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                        if let uuid = userDefaults.string(forKey: Globals.UUID_KEY) {
                            if (!uuid.isEmpty) {
                                Networking.shared.sendBatteryToServer(token, uuid, level: batteryState.level!, chargingStatus: batteryState.chargingStatus!, isPluggedIn: batteryState.isPluggedIn!, onSuccess: {
                                    DispatchQueue.main.async {
                                        self.lastBatteryState = batteryState
                                    }
                                }, onFail: { err in
                                    // Dont change the last battery state and retry next time
                                })
                            } // No UUID
                        } // No UUID
                    } // No token
                } else {
                    // No UserDefaults ?
                }
            } else {
                // Nothing has changed in the last 10 seconds.
            }
        }
    }
    
}
