//
//  BatteryManager.swift
//  BatterySync
//
//  Created by Jannik Klein on 04.12.25.
//

import IOKit.ps
import SwiftUI

struct BatteryStatus : Codable {
    var valid: Bool = false
    var level: Double? = nil
    var chargingStatus: Bool? = nil
    var isPluggedIn: Bool? = nil
}

class BatteryManager {
    
    static var shared = BatteryManager()
    
    public func getBatteryStatus() -> BatteryStatus {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef],
              let description = IOPSGetPowerSourceDescription(info, sources.first!)?.takeUnretainedValue() as? [String: Any],
              let currentCapacityInt = description[kIOPSCurrentCapacityKey as String] as? Int ,
              let chargingStatus = description[kIOPSIsChargingKey as String] as? Bool,
              let powerSourceState = description[kIOPSPowerSourceStateKey as String] as? String else {

            return BatteryStatus(valid: false)
        }
        
        let isPluggedIn = (powerSourceState == kIOPSACPowerValue)
        
        let currentCapacity: Double = Double(currentCapacityInt) / 100
        
        let newBatteryStatus = BatteryStatus(valid: true, level: currentCapacity, chargingStatus: chargingStatus, isPluggedIn: isPluggedIn)
        
        //WidgetManager.shared.sendOwnBatteryUpdateToAllWidgets()
        
        return newBatteryStatus
    }
}
