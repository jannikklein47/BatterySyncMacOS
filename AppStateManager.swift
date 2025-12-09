//
//  AppStateManager.swift
//  BatterySync
//
//  Created by Jannik Klein on 03.12.25.
//

// MARK: - App State and Navigation Manager

import Foundation
import Combine // Needed for ObservableObject

enum AppScreen {
    case launchCheck // New state for initial checking
    case login
    case home
    case registerDevice
    case serviceDown
}

class AppStateManager: ObservableObject {
    
    // Published properties automatically notify SwiftUI when they change
    @Published var currentScreen: AppScreen = .launchCheck
    @Published var username: String? = nil
    @Published var displayName: String? = nil
    @Published var deviceList: [Device] = []
    @Published var deviceRegistered: Bool = false
    @Published var otpCreatable: Bool? = nil
    @Published var serviceAvailabilityError: String? = nil
    @Published var backgroundServiceRunning: Bool = false
    
    
    // Central function for navigation
    func navigate(to screen: AppScreen) {
        DispatchQueue.main.async {
            self.currentScreen = screen
        }
        
    }
    
    func checkServiceAvailability(onSuccess: @escaping () -> Void) {
        Networking.shared.checkServiceAvailability(onSuccess: {
            onSuccess()
            DispatchQueue.main.async {
                if (self.currentScreen == .serviceDown) {
                    self.navigate(to: .home)
                }
            }
            
        }, onFail: { err in
            DispatchQueue.main.async {
                self.serviceAvailabilityError = err
                self.navigate(to: .serviceDown)
            }
            
        })
    }
    
    // Initial networking checks
    func performInitialCheck() {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: "accessToken") {
                // We have an access token. check its validity
                Networking.shared.checkAccess(token, onSuccess: { un in
                    // We have access and are logged in.+
                    DispatchQueue.main.async {
                        self.username = un
                    }
                    
                    print("Got username")
                    
                    
                    // first step: load the device list
                    Networking.shared.getDeviceList(token, onSuccess: { dl in
                        // Could load device list
                        DispatchQueue.main.async {
                            self.deviceList = dl
                        }
                        
                        print("Got devicelist")
                        
                    }, onFail: { err in
                        // We could not load device list.
                    })
                    
                    // second step: Is this macbook registered?
                    if let uuid = userDefaults.string(forKey: "uuid") {
                        Networking.shared.checkRegistration(token, uuid, onSuccess: { dn in
                            // This macbook is registered
                            DispatchQueue.main.async {
                                self.displayName = dn
                                self.deviceRegistered = true
                                self.navigate(to: .home)
                            }
                            print("Got registered")
                            return
                            
                        }, onFail: { err in
                            // This macbook has a uuid but it is invalid.
                            print("Did not get registered")
                            DispatchQueue.main.async {
                                self.deviceRegistered = false
                                self.navigate(to: .home)
                            }
                            return
                        })
                    } else {
                        // No UUID is available.
                        print("No uuid available")
                        DispatchQueue.main.async {
                            self.deviceRegistered = false
                            self.navigate(to: .home)
                        }
                        return
                    }
                    
                }, onFail: { err in
                    // We have an access token but it is invalid
                    self.checkServiceAvailability(onSuccess: {
                        self.navigate(to: .login)
                    })
                    return
                    
                })
            } else {
                // We do not have an available access token
                navigate(to: .login)
                return
            }
        } else {
            // We cannot access the user defaults
            navigate(to: .login)
            return
        }
    }
    
    func login(username: String, password: String, onFailure: @escaping (String) -> Void) {
        // Try to login with given credentials
        Networking.shared.login(username, password, onSuccess: { token in
            // Login successful, got an access token
            if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
                userDefaults.set(token, forKey: Globals.ACCESS_TOKEN_KEY)
                print("Set token")
                // Getting the username
                Networking.shared.checkAccess(token, onSuccess: { un in
                    // Got a username
                    DispatchQueue.main.async {
                        print("Set username")
                        self.username = un
                    }
                    
                    // Getting the users device list
                    Networking.shared.getDeviceList(token, onSuccess: { dl in
                        // Got a device list and parsed it
                        DispatchQueue.main.async {
                            print("Set devicelist")
                            self.deviceList = dl
                        }
                        // Now navigate to home
                        print("Navigate to home")
                        self.navigate(to: .home)
                        
                    }, onFail: { err in
                        // Something went wrong here, handle it
                        print("Failed to get devicelist \(err)")
                        onFailure("Unbekannter interner Fehler")
                    })
                    
                }, onFail: { err in
                    // Do not cancel login, handle something else here...
                    print("Failed to get username \(err)")
                    onFailure("Unbekannter interner Fehler")
                })
            } else {
                onFailure("Unbekannter interner Fehler")
            }
        }, onFail: { err in
            // Login failed!
            onFailure(err)
        })
    }
    
    func register(username: String, password: String, onFailure: @escaping (String) -> Void) {
        // Try to register with given credentials
        Networking.shared.register(username, password, onSuccess: { token in
            // register successful, got an access token
            if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
                userDefaults.set(token, forKey: Globals.ACCESS_TOKEN_KEY)
                // Getting the username
                Networking.shared.checkAccess(token, onSuccess: { un in
                    // Got a username
                    DispatchQueue.main.async {
                        self.username = un
                    }
                    
                    // Getting the users device list
                    Networking.shared.getDeviceList(token, onSuccess: { dl in
                        // Got a device list and parsed it
                        DispatchQueue.main.async {
                            self.deviceList = dl
                            
                        }
                        // Now navigate to home
                        self.navigate(to: .home)

                    }, onFail: { err in
                        // Something went wrong here, handle it
                    })
                    
                }, onFail: { err in
                    // Do not cancel login, handle something else here...
                })
            } else {
                onFailure("Unbekannter Interner Fehler")
            }
        }, onFail: { err in
            // Register failed!
            onFailure(err)
        })
    }
    
    func renameDevice(newName: String, onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                if let uuid = userDefaults.string(forKey: Globals.UUID_KEY) {
                    Networking.shared.renameDevice(token, uuid: uuid, newName: newName, onSuccess: { newName in
                        DispatchQueue.main.async {
                            self.displayName = newName
                            onSuccess()
                        }
                    }, onFail: { err in
                        onFail(err)
                    })
                }
            }
        }
    }
    
    func registerDevice(onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                let batteryStatus = BatteryManager.shared.getBatteryStatus()
                Networking.shared.registerDevice(token, battery: batteryStatus.level ?? 0.0, onSuccess: { uuid in
                    userDefaults.set(uuid, forKey: Globals.UUID_KEY)
                    Networking.shared.checkRegistration(token, uuid, onSuccess: { dn in
                        DispatchQueue.main.async {
                            self.displayName = dn
                            onSuccess()
                        }
                    }, onFail: { err in
                        self.displayName = "Unbekannt"
                        onSuccess()
                    })
                }, onFail: { err in
                    onFail(err)
                })
            } else {
                onFail("Kein Zugang.")
            }
        } else {
            onFail("Kein Zugang.")
        }
    }
    
    func refresh() {
        
            if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
                if let token = userDefaults.string(forKey: "accessToken") {
                    // We have an access token. check its validity
                    Networking.shared.checkAccess(token, onSuccess: { un in
                        // We have access and are logged in.+
                        DispatchQueue.main.async {
                            self.username = un
                        }
                        
                        
                        // first step: load the device list
                        Networking.shared.getDeviceList(token, onSuccess: { dl in
                            // Could load device list
                            DispatchQueue.main.async {
                                self.deviceList = dl
                            }
                            
                        }, onFail: { err in
                            // We could not load device list.
                        })
                        
                        // second step: Is this macbook registered?
                        if let uuid = userDefaults.string(forKey: "uuid") {
                            Networking.shared.checkRegistration(token, uuid, onSuccess: { dn in
                                // This macbook is registered
                                DispatchQueue.main.async {
                                    self.displayName = dn
                                    self.deviceRegistered = true
                                    
                                    // Our uuid is valid, now we can check for notifications
                                    Networking.shared.getDueNotifications(token, uuid, onSuccess: { notis in
                                        for n in notis {
                                            
                                            if n.type == "CHARGEREMINDER" {
                                                NotificationManager.shared.sendLocalNotification(title: "Dein \(n.targetName ?? "") ist bald leer.", body: "Lade dein Gerät auf. Es wird in spätestens 2 Stunden leer sein.")
                                            } else if n.type == "CONTENT" {
                                                NotificationManager.shared.sendLocalNotification(title: n.title ?? "", body: n.content ?? "")
                                            }
                                        }
                                    }, onFail: { err in
                                        // Could not get notifications
                                    })
                                }
                                
                            }, onFail: { err in
                                // This macbook has a uuid but it is invalid.
                                DispatchQueue.main.async {
                                    self.deviceRegistered = false
                                }
                            })
                        } else {
                            // No UUID is available.
                            DispatchQueue.main.async {
                                self.deviceRegistered = false
                            }
                            return
                        }
                        
                    }, onFail: { err in
                        // We have an access token but it is invalid

                        return
                    })
                } else {
                    // We do not have an available access token
                    return
                }
            } else {
                // We cannot access the user defaults
                return
            }
    }
    
    func refreshDevices() {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: "accessToken") {
                // first step: load the device list
                Networking.shared.getDeviceList(token, onSuccess: { dl in
                    // Could load device list
                    DispatchQueue.main.async {
                        self.deviceList = dl
                    }
                    
                }, onFail: { err in
                    // We could not load device list.
                })
                
            } else {
                // We do not have an available access token
                return
            }
        } else {
            // We cannot access the user defaults
            return
        }
    }
    
    func checkOtpCreatable(id: Int) {
        print("Check OTP creatable for id \(id)...")
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                Networking.shared.checkOtpCreatable(token, id, onSuccess: { canCreate in
                    print("Request succeeded")
                    DispatchQueue.main.async {
                        self.otpCreatable = canCreate
                    }
                }, onFail: { err in
                    print("Error in request: \(err)")
                    DispatchQueue.main.async {
                        self.otpCreatable = nil
                    }
                })
            } else {
                DispatchQueue.main.async {
                    self.otpCreatable = nil
                }
            }
        } else {
            DispatchQueue.main.async {
                self.otpCreatable = nil
            }
        }
    }
    
    func sendOTPToDevice(id: Int, onSuccess: @escaping () -> Void) {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                Networking.shared.sendOTPToDevice(token, id, onSuccess: {
                    print("Request succeeded")
                    onSuccess()
                }, onFail: { err in
                    print("Error in request: \(err)")
                })
            }
        }
    }
    
    func confirmOTP(id: Int, otp: String, onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                Networking.shared.confirmOTP(token, otp, id, onSuccess: { uuid in
                    print("Received new uuid.")
                    userDefaults.set(uuid, forKey: Globals.UUID_KEY)
                    Networking.shared.checkRegistration(token, uuid, onSuccess: { dn in
                        DispatchQueue.main.async {
                            self.displayName = dn
                            self.deviceRegistered = true
                            self.navigate(to: .home)
                            onSuccess()
                        }
                    }, onFail: { err in
                        self.displayName = "Unknown"
                        self.deviceRegistered = true
                        self.navigate(to: .home)
                        onSuccess()
                    })
                }, onFail: { err in
                    onFail(err)
                })
            }
        }
    }
    
    func instantLink(id: Int, onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                Networking.shared.instantLink(token, id, onSuccess: { uuid in
                    print("Received new uuid.")
                    userDefaults.set(uuid, forKey: Globals.UUID_KEY)
                    Networking.shared.checkRegistration(token, uuid, onSuccess: { dn in
                        DispatchQueue.main.async {
                            self.displayName = dn
                            self.deviceRegistered = true
                            self.navigate(to: .home)
                            onSuccess()
                        }
                    }, onFail: { err in
                        self.displayName = "Unknown"
                        self.deviceRegistered = true
                        self.navigate(to: .home)
                        onSuccess()
                    })
                }, onFail: { err in
                    onFail(err)
                })
            }
        }
    }
    
    func logoutWithoutDelete() {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                if let uuid = userDefaults.string(forKey: Globals.UUID_KEY) {
                    Networking.shared.logoutNoDelete(token, uuid, onSuccess: {
                        userDefaults.removeObject(forKey: Globals.ACCESS_TOKEN_KEY)
                        
                        DispatchQueue.main.async {
                            self.username = nil
                            self.deviceList = []
                            self.displayName = nil
                            self.deviceRegistered = false
                        }
                        

                        self.navigate(to: .login)
                    }, onFail: { err in
                        print("Logout err \(err)")
                    })
                }
            }
        }
    }
    
    func logoutWithDelete() {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            if let token = userDefaults.string(forKey: Globals.ACCESS_TOKEN_KEY) {
                if let uuid = userDefaults.string(forKey: Globals.UUID_KEY) {
                    Networking.shared.logoutWithDelete(token, uuid, onSuccess: {
                        userDefaults.removeObject(forKey: Globals.ACCESS_TOKEN_KEY)
                        
                        DispatchQueue.main.async {
                            self.username = nil
                            self.deviceList = []
                            self.displayName = nil
                            self.deviceRegistered = false
                        }
                        

                        self.navigate(to: .login)
                    }, onFail: { err in
                        
                    })
                }
            }
        }
    }
    
    func logoutNoAction() {
        if let userDefaults = UserDefaults(suiteName: "group.BatterySync.MacOS") {
            userDefaults.removeObject(forKey: Globals.ACCESS_TOKEN_KEY)
            self.username = nil
            self.deviceList = []
            self.displayName = nil
            self.deviceRegistered = false

            self.navigate(to: .login)
        }
    }
}
