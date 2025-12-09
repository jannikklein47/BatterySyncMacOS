//
//  RegisterDevicePage.swift
//  BatterySync
//
//  Created by Jannik Klein on 04.12.25.
//

import AppKit
import SwiftUI
struct RegisterDevicePage: View {
    
    @EnvironmentObject var stateManager: AppStateManager
    
    @State private var showPopup: Bool = false
    @State private var selectedDevice: Device? = nil
    @State private var inputCode: String = ""
    @State private var showCodeFieldAfterRequest = false
    @State private var otpError: String? = nil
    
    // This action closure is used to navigate back
    var navigateTo: (AppScreen) -> Void = { _ in
    }
    
    var body: some View {
        // 1. ZStack for the background gradient and the content card
        ZStack {

            
            // Content Card and Main Layout
            VStack {
                
                Text("Registriere dein MacBook")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Verknüpfe eines dieser Geräte:")
                        .font(.default)
                        .fontWeight(.semibold)
                        .padding(10)
                    
                    ForEach(stateManager.deviceList) { device in
                        
                        Button {
                            withAnimation(.easeOut(duration: 0.3)) {
                                showPopup = true
                                selectedDevice = device
                                stateManager.checkOtpCreatable(id: device.id)
                            }
                        } label: {
                            HStack() {
                                Text(device.name)
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .padding(12)
                                Spacer()
                                Text("\(device.requiresOtp ? "OTP" : "Frei")")
                                    .font(.subheadline)
                                    .padding(12)
                                    .foregroundStyle(device.requiresOtp ? .red : .green)
                            }.contentShape(Rectangle())
                        }
                            .disabled(showPopup)
                            .buttonStyle(.plain)
                            .glassEffect(.regular.interactive())
                            .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                        
                        
                    }
                    
                }
                
                HStack {
                    Button {
                        stateManager.navigate(to: .home)
                    } label: {
                        Text("Zurück").padding(12).contentShape(Rectangle())
                    }.disabled(showPopup)
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive())
                        .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                    
                    Spacer()
                    
                    Button {
                        stateManager.refresh()
                    } label: {
                        Text("Aktualisieren").padding(12).contentShape(Rectangle())
                    }.disabled(showPopup)
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive())
                        .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                }.padding(.top, 12)
                
                
            }
            .padding(24)
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
            .cornerRadius(24)
            
            if (showPopup && selectedDevice != nil) {
                VStack {
                    if (!selectedDevice!.requiresOtp) {
                        VStack (alignment: .center, spacing: 10) {
                            Text("Dieses Gerät benötigt kein One-Time Password. Du kannst es jetzt verknüpfen.")
                                .font(.default)
                            
                            if (otpError != nil) {
                                Text("Fehler: \(otpError!)")
                                    .font(.default)
                                    .foregroundStyle(.red)
                            }
                            
                            HStack {
                                Button {
                                    stateManager.instantLink(id: selectedDevice!.id, onSuccess: {}, onFail: { err in
                                        otpError = err
                                    })
                                } label: {
                                    Text("Jetzt Verknüpfen").padding(12).contentShape(Rectangle())
                                }
                                    .buttonStyle(.plain)
                                    .glassEffect(.regular.interactive())
                                    .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                                Button {
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        showPopup = false
                                        selectedDevice = nil
                                        stateManager.otpCreatable = nil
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
                    } else if (selectedDevice!.requiresOtp && stateManager.otpCreatable == true) {
                        if (!showCodeFieldAfterRequest) {
                            VStack (alignment: .center, spacing: 10) {
                                Text("Um dieses Gerät zu verknüpfen ist die Eingabe eines One-Time Passwords erforderlich.")
                                    .font(.default)
                                HStack {
                                    Button {
                                        stateManager.sendOTPToDevice(id: selectedDevice!.id, onSuccess: {
                                            showCodeFieldAfterRequest = true
                                        })
                                    } label: {
                                        Text("Code senden").padding(12).contentShape(Rectangle())
                                    }
                                        .buttonStyle(.plain)
                                        .glassEffect(.regular.interactive())
                                        .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                                    Button {
                                        withAnimation(.easeOut(duration: 0.3)) {
                                            showPopup = false
                                            selectedDevice = nil
                                            stateManager.otpCreatable = nil
                                            otpError = nil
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
                        } else {
                            VStack (alignment: .center, spacing: 10) {
                                Text("Ein One-Time Password wurde an dein Gerät versendet. Bitte gib es hier ein.")
                                    .font(.default)
                                
                                if (otpError != nil) {
                                    Text("Fehler: \(otpError!)")
                                        .font(.default)
                                        .foregroundStyle(.red)
                                }
                                
                                TextField("", text: $inputCode)
                                    .cornerRadius(6)
                                HStack {
                                    Button {
                                        otpError = nil
                                        stateManager.confirmOTP(id: selectedDevice!.id, otp: inputCode, onSuccess: {}, onFail: { err in
                                            otpError = err
                                            inputCode = ""
                                        })
                                    } label: {
                                        Text("Bestätigen").padding(12).contentShape(Rectangle())
                                    }
                                        .buttonStyle(.plain)
                                        .glassEffect(.regular.interactive())
                                        .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                                    
                                    Button {
                                        withAnimation(.easeOut(duration: 0.3)) {
                                            showPopup = false
                                            selectedDevice = nil
                                            stateManager.otpCreatable = nil
                                            showCodeFieldAfterRequest = false
                                            otpError = nil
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
                        }
                        
                    } else if (selectedDevice!.requiresOtp && stateManager.otpCreatable == false) {
                        VStack (alignment: .center, spacing: 10) {
                            Text("Ein One-Time Password wurde bereits versendet. Bitte gib es hier ein oder warte max. 5 Minuten und generier einen Neuen.")
                                .font(.default)
                            
                            if (otpError != nil) {
                                Text("Fehler: \(otpError!)")
                                    .font(.default)
                                    .foregroundStyle(.red)
                            }
                            
                            TextField("", text: $inputCode)
                                .cornerRadius(6)
                            
                            HStack {
                                Button {
                                    otpError = nil
                                    stateManager.confirmOTP(id: selectedDevice!.id, otp: inputCode, onSuccess: {}, onFail: { err in
                                        otpError = err
                                        inputCode = ""
                                    })
                                } label: {
                                    Text("Bestätigen").padding(12).contentShape(Rectangle())
                                }
                                    .buttonStyle(.plain)
                                    .glassEffect(.regular.interactive())
                                    .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                                
                                Button {
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        showPopup = false
                                        selectedDevice = nil
                                        stateManager.otpCreatable = nil
                                        otpError = nil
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
                    } else if (selectedDevice!.requiresOtp && stateManager.otpCreatable == nil) {
                        VStack (alignment: .center, spacing: 10) {
                            Text("Warte...")
                                .font(.default)
                            
                            Button {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    showPopup = false
                                    selectedDevice = nil
                                    stateManager.otpCreatable = nil
                                    otpError = nil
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
                    }
                    
                    
                    
                }.padding(24).transition(.opacity).shadow(radius: 12)
                
            }
            
        }
    }
}


#Preview {
    RegisterDevicePage().frame(width: 400, height: 600).environmentObject(AppStateManager())
}
