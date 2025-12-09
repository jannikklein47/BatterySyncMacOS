//
//  AppWidgetBundle.swift
//  AppWidget
//
//  Created by Jannik Klein on 05.12.25.
//

import WidgetKit
import SwiftUI

@main
struct AppWidgetBundle: WidgetBundle {
    var body: some Widget {
        RowWidget()
        GridWidget()
        AppWidgetControl()
    }
}
