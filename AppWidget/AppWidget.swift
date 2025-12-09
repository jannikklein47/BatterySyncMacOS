//
//  AppWidget.swift
//  AppWidget
//
//  Created by Jannik Klein on 05.12.25.
//

import WidgetKit
import SwiftUI

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), devices: [Device(id: 1, name: "Gerät", battery: 0.7, chargingStatus: true, isPluggedIn: true, isShown: true)], configuration: ConfigurationAppIntent())
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
        SimpleEntry(date: Date(), devices: [Device(id: 1, name: "Gerät", battery: 0.7, chargingStatus: true, isPluggedIn: true, isShown: true)], configuration: configuration)
    }
    
    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        var entries: [SimpleEntry] = []

        entries.append(SimpleEntry(date: Date(), devices: loadDevices(), configuration: ConfigurationAppIntent()))

        return Timeline(entries: entries, policy: .atEnd)
    }

//    func relevances() async -> WidgetRelevances<ConfigurationAppIntent> {
//        // Generate a list containing the contexts this widget is relevant in.
//    }
}

struct SimpleEntry: TimelineEntry {
    var date: Date
    
    let devices: [Device]
    
    let configuration: ConfigurationAppIntent
}

struct GridWidgetEntryView : View {
    @Environment(\.widgetFamily) var family
    
    var entry: Provider.Entry
    
    private struct LayoutConfig {
        let columns: [GridItem]
        let cellCount: Int
    }
    
    private var layout: LayoutConfig {
        switch family {
        case .systemSmall:
            return LayoutConfig(columns: [GridItem(.flexible(), spacing: 16)], cellCount: 2)
        case .systemMedium:
            return LayoutConfig(columns: Array(repeating: .init(.flexible(), spacing: 16), count: 2), cellCount: 2)
        case .systemLarge:
            return LayoutConfig(columns: Array(repeating: .init(.flexible(), spacing: 16), count: 2), cellCount: 4)
        default: return LayoutConfig(columns: [GridItem(.flexible())], cellCount: 1)
        }
    }

    var body: some View {
        // Widget content
        
        VStack(spacing: 0) {
            LazyVGrid(columns: layout.columns, spacing: 16) {
                ForEach(0..<layout.cellCount * layout.columns.count, id: \.self) { index in
                    
                    if index < entry.devices.count && entry.devices[index].isShown == true {
                        DeviceEntryView(device: entry.devices[index])
                    } else {
                        //DeviceEntryView(device: device(name: "", battery: -1, isShown: true, chargingStatus: false, isPluggedIn: false))
                        InactiveDeviceEntryView()
                    }
                }
            }
        }
    }
}

struct RowWidgetEntryView : View {
    @Environment(\.widgetFamily) var family
    
    var entry: Provider.Entry

    var body: some View {
        // Widget content
        
        VStack(spacing: 16) {
            ForEach(entry.devices) { device in
                DeviceEntryView(device: device)
            }
        }
    }
}


struct DeviceEntryView : View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.widgetFamily) var family
    
    let device : Device
    
    var body: some View {
        VStack {
            VStack {
                HStack() {
                    Text(device.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .minimumScaleFactor(0.5)
                        .lineLimit(2)
                    Spacer()
                    
                    if (device.chargingStatus == true) {
                        Image(systemName: "powerplug.fill").foregroundStyle(Color.blue)
                            .frame(width: 6)
                            .fontWidth(.compressed)
                    } else if (device.isPluggedIn == true) {
                        Image(systemName: "pause.circle.fill")
                            .frame(width: 6)
                            .fontWidth(.compressed)
                            .opacity(0.4)
                    }
                    
                    Text("\(Int(device.battery * 100))%")
                        .font(.subheadline)
                        .foregroundStyle(
                            device.chargingStatus == true ? Color.blue :
                            device.battery <= 0.3 && device.battery > 0.15 ? Color.orange : device.battery <= 0.15 ? Color.red : Color.green)
                }
                
                ProgressView(value: device.battery)
                    .tint(
                        device.chargingStatus == true ? .blue :
                            device.battery <= 0.3 && device.battery > 0.15 ? .orange : device.battery <= 0.15 ? .red : .green)
            }.padding(12)
        }
        .background(colorScheme == .light ? Color.gray.opacity(0.1) : Color.gray.opacity(0.6))
        .cornerRadius(12)
        .frame(height: family == .systemLarge ? 66 : 58)
    }
}

struct InactiveDeviceEntryView : View {
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        VStack {
            VStack {
                
                HStack {}.frame(height: 16)
                
                ProgressView(value: 0.0)
                    .tint(.gray)
            }.padding(12)
                .frame(height: family == .systemLarge ? 66 : 58)
        }
        .background(colorScheme == .light ? Color.gray.opacity(0.1) : Color.gray.opacity(0.6))
        .cornerRadius(12)
    }
}


func loadDevices() -> [Device] {
    if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
        if let data = userDefaults.string(forKey: "deviceList") {

            if let decoded = try? JSONDecoder().decode([Device].self, from: data.data(using: .utf8)!) {
                return decoded
            } else {
                return [Device(id: 0,name: "Decoding Error! " + String(Date().timeIntervalSince1970), battery: 0, chargingStatus: false, isPluggedIn: false, isShown: true)]
            }
        } else {
            return [Device(id: 0,name: "No Data! " + String(Date().timeIntervalSince1970), battery: 0, chargingStatus: false, isPluggedIn: false,isShown: true )]
        }
    } else {
        return [Device(id: 0,name: "Error: No UserDefaults! " + String(Date().timeIntervalSince1970), battery: 0, chargingStatus: false, isPluggedIn: false,isShown: true)]
    }
    
}

struct GridWidget: Widget {
    let kind: String = "Widget with grid layout"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            GridWidgetEntryView(entry: entry)
                .containerBackground(.clear, for: .widget)
        }
    }
}

struct RowWidget: Widget {
    let kind: String = "Widget with list layout"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            RowWidgetEntryView(entry: entry)
                .containerBackground(.clear, for: .widget)
        }
    }
}
