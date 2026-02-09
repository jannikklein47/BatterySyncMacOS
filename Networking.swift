//
//  Networking.swift
//  BatterySync
//
//  Created by Jannik Klein on 03.12.25.
//

import AppKit

struct Networking {
    
    static var shared = Networking()
    
    // MARK: - Networking functions
    
    /// Success is called when services are reachable
    func checkServiceAvailability(onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/debug") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbingung zum Server möglich.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                onSuccess()
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        task.resume()
    }
    
    /// Returns a username if successful
    func checkAccess(_ token: String, onSuccess: @escaping (String) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/login/auth") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    onSuccess(responseString)
                    return
                } else {
                    onFail("Could not serialize data from server.")
                    return
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        task.resume()
    }
    
    /// Returns the local devices serverside registrated name if successful
    func checkRegistration(_ token: String, _ uuid: String, onSuccess: @escaping (String) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/uuid?uuid=\(uuid)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    struct UsernameAnswer: Decodable {
                        var name: String?
                    }
                    
                    let jsonData = responseString.data(using: .utf8)
                    
                    if let decoded = try? JSONDecoder().decode(UsernameAnswer.self, from: jsonData!) {
                        onSuccess(decoded.name ?? "Unknown")
                        return
                    } else {
                        onFail("JSON-Dekodierung fehlgeschlagen.")
                        return
                    }
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                    return
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    /// Returns accessToken if successful
    func login(_ username: String, _ password: String, onSuccess: @escaping (String) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/login?email=\(username)&password=\(password)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    onSuccess(responseString)
                    return
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                    return
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    /// Returns accessToken if successful
    func register(_ username: String, _ password: String, onSuccess: @escaping (String) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/login/register?email=\(username)&password=\(password)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    onSuccess(responseString)
                    return
                } else {
                    onFail("Ungültige Daten vom Server erhalten..")
                    return
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    /// Returns an array of user devices if successful
    func getDeviceList(_ token: String, onSuccess: @escaping ([Device]) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    
                    let jsonData = responseString.data(using: .utf8)
                    
                    if let decoded = try? JSONDecoder().decode([Device].self, from: jsonData!) {
                        // If we can decode the list, it is valid and safe to use in a widget.
                        WidgetManager.shared.sendUpdateToAllWidgets(jsonString: responseString)
                        onSuccess(decoded)
                        return
                    } else {
                        onFail("JSON-Dekodierung fehlgeschlagen.")
                        return
                    }
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                    return
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    /// Returns a boolean indication the availability of creating an OTP for a device
    func checkOtpCreatable(_ token: String, _ deviceId: Int, onSuccess: @escaping (Bool) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/otpCreatable?id=\(deviceId)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    
                    struct StatusJson: Decodable {
                        let status: Bool
                    }
                    
                    let jsonData = responseString.data(using: .utf8)
                    if let decoded = try? JSONDecoder().decode(StatusJson.self, from: jsonData!) {
                        onSuccess(decoded.status)
                        return
                    } else {
                        onFail("JSON-Dekodierung fehlgeschlagen.")
                        return
                    }
                    
                    
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                    return
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    /// Sends a otp to a user
    func sendOTPToDevice(_ token: String, _ deviceId: Int, onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/otp?id=\(deviceId)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                onSuccess()
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    /// Try to grab a new uuid with otp
    func confirmOTP(_ token: String, _ otp: String, _ deviceId: Int, onSuccess: @escaping (String) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/newUuid?id=\(deviceId)&otp=\(otp)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    onSuccess(responseString)
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
        
    }
    
    /// Try to grab a new uuid without otp
    func instantLink(_ token: String, _ deviceId: Int, onSuccess: @escaping (String) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/newUuid?id=\(deviceId)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    onSuccess(responseString)
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
        
    }
    
    /// Registers this macbook as a new device | returns a uuid if successful
    func registerDevice(_ token: String, battery: Double, onSuccess: @escaping (String) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/register?system=laptop&battery=\(battery)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    onSuccess(responseString)
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    /// Logout without deletion
    func logoutNoDelete(_ token: String, _ uuid: String, onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/logout/inactive?uuid=\(uuid)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Could not connect to server.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Invalid response from server.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                onSuccess()
            } else if (httpResponse.statusCode == 401) {
                onSuccess()
            } else {
                onFail("Status code \(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
        
    }
    
    /// Logout with deletion
    func logoutWithDelete(_ token: String, _ uuid: String, onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/logout/delete?uuid=\(uuid)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                onSuccess()
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
        
    }
    
    /// Rename this macbook
    func renameDevice(_ token: String, uuid: String, newName: String, onSuccess: @escaping (String) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/device/name?uuid=\(uuid)&name=\(newName)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    onSuccess(responseString)
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
        
    }
    
    /// Sends a otp to a user
    func sendBatteryToServer(_ token: String, _ uuid: String, level: Double, chargingStatus: Bool, isPluggedIn: Bool, onSuccess: @escaping () -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/battery/secure?uuid=\(uuid)&battery=\(level)&chargingStatus=\(chargingStatus)&isPluggedIn=\(isPluggedIn)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                onSuccess()
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    /// Get due notifications
    func getDueNotifications(_ token: String, _ uuid: String, onSuccess: @escaping ([AppNotification]) -> Void, onFail: @escaping (String) -> Void) {
        guard let url = URL(string: "\(Globals.HTTPS)\(Globals.IPADDRESS):\(Globals.PORT)/notification/due?uuid=\(uuid)") else {
            onFail("Could not create URL.")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("\(token)", forHTTPHeaderField: "Authorization")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error with request: \(error)")
                onFail("Keine Verbindung zum Server möglich.")
                return
            }
            
            guard let data = data else {
                onFail("Keine Daten vom Server erhalten.")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                onFail("Keine Antwort vom Server erhalten.")
                return
            }
            
            if (httpResponse.statusCode == 200) {
                if let responseString = String(data: data, encoding: .utf8) {
                    
                    let jsonData = responseString.data(using: .utf8)
                    
                    if let decoded = try? JSONDecoder().decode([AppNotification].self, from: jsonData!) {
                        onSuccess(decoded)
                        return
                    } else {
                        onFail("JSON-Dekodierung fehlgeschlagen.")
                        return
                    }
                } else {
                    onFail("Ungültige Daten vom Server erhalten.")
                    return
                }
            } else {
                onFail("\(httpResponse.statusCode)")
                return
            }
        }
        
        task.resume()
    }
    
    
}
