//
//  LoginPage.swift
//  BatterySync
//
//  Created by Jannik Klein on 03.12.25.
//

import AppKit
import SwiftUI
struct HomePage: View {
    
    @EnvironmentObject var stateManager: AppStateManager
    @Environment(\.colorScheme) var colorScheme
    
    @State private var showLogoutPopup: Bool = false
    @State private var showRenamePopup: Bool = false
    @State private var renameInput: String = ""
    @State private var renameError: String? = nil
    @State private var registerLoading: Bool = false
    
    // This action closure is used to navigate back
    var navigateTo: (AppScreen) -> Void = { _ in
    }
    
    var body: some View {
        // 1. ZStack for the background gradient and the content card
        ZStack {

            
            // Content Card and Main Layout
            VStack {
                if (!stateManager.deviceRegistered) {
                    VStack(alignment: .center, spacing: 10) {
                        
                        if (stateManager.username != nil) {
                            Text("Hallo, \(stateManager.username!)")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                        } else {
                            Text("Lade...")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                        }
                        
                        Text("Dieses MacBook ist noch nicht registriert.")
                            .font(.headline)
                            .padding(.bottom, 6)
                        
                        HStack {
                            Button {
                                registerLoading = true
                                stateManager.registerDevice(onSuccess: {
                                    registerLoading = false
                                    stateManager.refresh()
                                }, onFail: { err in
                                    registerLoading = false
                                })
                            } label: {
                                Text("Als neues Gerät registrieren").padding(12).contentShape(Rectangle())
                            }.disabled(showLogoutPopup || registerLoading)
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive())
                                .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                            
                            Spacer()
                            
                            Button {
                                navigateTo(.registerDevice)
                            } label: {
                                Text("Altes Gerät ersetzen").padding(12).contentShape(Rectangle())
                            }.disabled(showLogoutPopup || showRenamePopup || registerLoading)
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive())
                                .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                        }
                        
                        
                        
                    }
                } else if (stateManager.displayName != nil) {
                    
                    Text("\(stateManager.displayName!)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    HStack {
                        Text("Angemeldet als")
                            .font(.subheadline)
                        if (stateManager.username != nil) {
                            Text("\(stateManager.username!)")
                                .font(.subheadline)
                                .fontWeight(.bold)
                        } else {
                            Text("Lade...")
                                .font(.subheadline)
                                .fontWeight(.bold)
                        }
                    }.opacity(0.6)
                }
                
                
                VStack(alignment: .center, spacing: 10) {
                    Text("Meine Geräte")
                        .font(.largeTitle)
                        .fontWeight(.semibold)
                        .padding(10)
                    
                    ForEach(stateManager.deviceList) { device in
                        
                        VStack {
                            VStack {
                                HStack() {
                                    Text(device.name)
                                        .font(.headline)
                                        .fontWeight(.semibold)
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
                        .background(colorScheme == .light ? Color.white.opacity(0.6) : Color.gray.opacity(0.6))
                        .cornerRadius(12)
                        .shadow(radius: 6)
                    }
                    
                }
                
                HStack {
                    if (stateManager.backgroundServiceRunning) {
                        Text("Hintergrundservice läuft").font(.caption2)
                        Circle().frame(width: 5, height: 5).foregroundColor(.green)
                    } else {
                        Text("Hintergrundservice gestoppt").font(.caption2)
                        Circle().frame(width: 5, height: 5).foregroundColor(.red)
                    }
                    
                }.padding(12)
                
                HStack {
                    Button {
                        withAnimation(.easeOut(duration: 0.3)) {
                            showLogoutPopup = true
                        }
                    } label: {
                        Text("Abmelden").padding(12).contentShape(Rectangle())
                    }.disabled(showLogoutPopup || showRenamePopup)
                        .buttonStyle(.plain)
                        .glassEffect(.regular.tint(.red.opacity(0.05)).interactive())
                        .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                    
                    Spacer()
                    
                    if (stateManager.deviceRegistered) {
                        Button {
                            withAnimation(.easeOut(duration: 0.3)) {
                                showRenamePopup = true
                            }
                        } label: {
                            Text("Gerät umbenennen").padding(12).contentShape(Rectangle())
                        }.disabled(showLogoutPopup || showRenamePopup)
                            .buttonStyle(.plain)
                            .glassEffect(.regular.interactive())
                            .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                        
                        Spacer()
                    }
                    
                    Button {
                        stateManager.refresh()
                    } label: {
                        Text("Aktualisieren").padding(12).contentShape(Rectangle())
                    }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive())
                        .disabled(showLogoutPopup || showRenamePopup)
                        .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                }
                
            }
            .padding(12)
            .cornerRadius(24)
            //.blur(radius: showLogoutPopup || showRenamePopup ? 5 : 0)
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
            
            if (showLogoutPopup) {
                VStack {
                    if (stateManager.deviceRegistered) {
                        
                        VStack (alignment: .center, spacing: 10) {
                            Text("Wenn du dich abmeldest, dann wird die Verknüpfung zu diesem MacBook aufgehoben.")
                                .font(.title)
                            Text("Du kannst dein MacBook für eine optionale Verknüpfung freigeben, oder es permanent aus BatterySync löschen.")
                            Button {
                                stateManager.logoutWithoutDelete()
                            } label: {
                                Text("Freigeben & Abmelden").padding(12).contentShape(Rectangle())
                            }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive())
                                .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                            Button {
                                stateManager.logoutWithDelete()
                            } label: {
                                Text("Löschen & Abmelden").foregroundStyle(.red).padding(12).contentShape(Rectangle())
                            }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.tint(.red.opacity(0.1)).interactive())
                                .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                            Button {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    showLogoutPopup = false
                                }
                                
                            } label: {
                                Text("Abbrechen").padding(12).contentShape(Rectangle())
                            }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive())
                                .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                        }
                        .padding(24)
                        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
                        .cornerRadius(24)
                        .shadow(radius: 12)
                    } else {
                        VStack (alignment: .center, spacing: 10) {
                            Text("Abmelden")
                                .font(.title)
                            Text("Möchtest du dich wirklich abmelden?")
                            HStack {
                                Button {
                                    stateManager.logoutNoAction()
                                } label: {
                                    Text("Jetzt Abmelden").padding(12).contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive())
                                .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                                Button {
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        showLogoutPopup = false
                                    }
                                } label: {
                                    Text("Abbrechen").padding(12).contentShape(Rectangle())
                                }
                                    .buttonStyle(.plain)
                                    .glassEffect(.regular.interactive())
                                    .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                            }
                        }
                        .padding(24)
                        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
                        .cornerRadius(24)
                        .shadow(radius: 12)
                    }
                    
                }.padding(24).transition(.opacity)
                
            }
            
            if (showRenamePopup) {
                VStack {
                    
                    VStack (alignment: .center, spacing: 10) {
                        Text("Benenne dein MacBook um")
                            .font(.title)
                        
                        
                        
                        TextField("", text: $renameInput)
                            .cornerRadius(6)
                        
                        HStack {
                            Button {
                                stateManager.renameDevice(newName: renameInput, onSuccess: {
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        renameError = nil
                                        showRenamePopup = false
                                    }
                                    
                                }, onFail: { err in
                                    renameError = err
                                })
                            } label: {
                                Text("Umbenennen").padding(12).contentShape(Rectangle())
                            }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive())
                                .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                            Button {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    renameError = nil
                                    showRenamePopup = false
                                }
                            } label: {
                                Text("Abbrechen").padding(12).contentShape(Rectangle())
                            }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive())
                                .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                        }
                        
                        
                    }
                    .padding(24)
                    .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
                    .cornerRadius(24)
                    .transition(.opacity)
                    .shadow(radius: 12)
                    
                }.padding(24).transition(.opacity)
                
            }
        }.frame(width: 400)
    }
}


#Preview {
    HomePage().environmentObject(AppStateManager()).frame(height: 800)
}
