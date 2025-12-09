//
//  AppNotification.swift
//  BatterySync
//
//  Created by Jannik Klein on 09.12.25.
//

struct AppNotification : Codable, Equatable {
    var targetName: String? = nil
    var predictedZeroAt: String? = nil
    var content: String? = nil
    var type: String? = nil
    var title: String? = nil
}
