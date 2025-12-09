//
//  Device.swift
//  BatterySync
//
//  Created by Jannik Klein on 03.12.25.
//

struct Device: Codable, Equatable, Identifiable {
    var id: Int
    var name: String
    var battery: Double = 1.0
    var requiresOtp: Bool = true
    var chargingStatus: Bool? = false
    var isPluggedIn: Bool? = false
    var isShown: Bool? = true
}
