//
//  LoginPage.swift
//  BatterySync
//
//  Created by Jannik Klein on 03.12.25.
//

import AppKit
import SwiftUI
struct LoginPage: View {
    
    @EnvironmentObject var stateManager: AppStateManager
    
    // State variables for the text fields (required for SwiftUI TextFields)
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var repeatPassword: String = ""
    
    @State var isLoading = false
    @State var error: String? = nil
    
    @State var doRegister = false
    
    // This action closure is used to navigate back
    var navigateTo: (AppScreen) -> Void = { _ in
    }
    
    func fail(err: String) {
        error = err
        isLoading = false
    }
    
    var body: some View {
        // 1. ZStack for the background gradient and the content card
        ZStack {
            // Background Gradient (approximating the green/blue/dark colors)
            /*
            LinearGradient(gradient: Gradient(colors: [
                Color(red: 0.1, green: 0.5, blue: 0.4), // Darker Teal/Green
                Color(red: 0.05, green: 0.1, blue: 0.2), // Very Dark Blue
                Color.black // Black for the edges
            ]), startPoint: .topLeading, endPoint: .bottomTrailing)
            */
            
            // Content Card and Main Layout
            VStack {
                // Header
                Text("Willkommen bei")
                    .font(.title3)
                
                // "BatterySync" Title with Gradient
                Text("BatterySync")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    
                
                // Login Card
                if (!doRegister) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Anmelden")
                            .font(.largeTitle)
                            .fontWeight(.semibold)
                        
                        // Username Field
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Nutzername")
                                .font(.subheadline)
                            
                            TextField("", text: $username)
                                .cornerRadius(6)
                                .disabled(isLoading)
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Passwort")
                                .font(.subheadline)
                            
                            SecureField("", text: $password)
                                .cornerRadius(6)
                                .disabled(isLoading)
                        }
                        
                        if (error != nil) {
                            Text(error!).foregroundStyle(Color.red)
                        }
                        
                        // "Absenden" Button
                        Button {
                            // Action not implemented per request
                            
                            if (isLoading) {return}
                            
                            if (username.isEmpty) {
                                error = "Bitte einen Nutzernamen eingeben."
                            } else if (password.isEmpty) {
                                error = "Bitte ein Passwort eingeben."
                            } else {
                                error = ""
                                isLoading = true
                                stateManager.login(username: username, password: password, onFailure: fail)
                            }
                            
                        }
                        label: {
                            if (!isLoading) {
                                Text("Absenden")
                                    .fontWeight(.semibold)
                                    .padding(12).contentShape(Rectangle()).frame(maxWidth: .infinity)
                            } else {
                                Text("Warte...")
                                    .fontWeight(.semibold)
                                    .padding(12).contentShape(Rectangle())
                            }
                        }
                        .disabled(isLoading)
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive())
                        .shadow(color: Color.gray.opacity(0.3) ,radius: 3).frame(maxWidth: .infinity)
                        
                        
                        Button {
                            doRegister = true
                        } label: {
                            Text("Oder hier registrieren")
                        }
                        .disabled(isLoading)
                        .buttonStyle(.plain)
                    }
                    .padding(20)
                } else {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Registrieren")
                            .font(.largeTitle)
                            .fontWeight(.semibold)
                        
                        // Username Field
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Nutzername (min. 4 Zeichen)")
                                .font(.subheadline)
                            
                            TextField("", text: $username)
                                .cornerRadius(6)
                                .disabled(isLoading)
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Passwort (min. 8 Zeichen)")
                                .font(.subheadline)
                            
                            SecureField("", text: $password)
                                .cornerRadius(6)
                                .disabled(isLoading)
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Passwort wiederholen")
                                .font(.subheadline)
                            
                            SecureField("", text: $repeatPassword)
                                .cornerRadius(6)
                                .disabled(isLoading)
                        }
                        
                        if (error != nil) {
                            Text(error!).foregroundStyle(Color.red)
                        }
                        
                        // "Absenden" Button
                        Button {
                            // Action not implemented per request
                            
                            if (isLoading) {return}
                            
                            if (username.isEmpty) {
                                error = "Bitte einen Nutzernamen eingeben."
                            } else if (password.isEmpty) {
                                error = "Bitte ein Passwort eingeben."
                            } else if (repeatPassword.isEmpty) {
                                error = "Passwort muss wiederholt werden."
                            } else if (password.count < 8) {
                                error = "Passwort muss mindestens 8 Zeichen lang sein."
                            } else if (repeatPassword != password) {
                                error = "Passwörter müssen übereinstimmen"
                            } else {
                                error = ""
                                isLoading = true
                                stateManager.register(username: username, password: password, onFailure: fail)
                            }
                            
                        }
                        label: {
                            if (!isLoading) {
                                Text("Absenden")
                                    .fontWeight(.semibold)
                                    .padding(12).contentShape(Rectangle()).frame(maxWidth: .infinity)
                            } else {
                                Text("Warte...")
                                    .fontWeight(.semibold)
                                    .padding(12).contentShape(Rectangle()).frame(maxWidth: .infinity)
                            }
                        }
                            .disabled(isLoading)
                            .buttonStyle(.plain)
                            .glassEffect(.regular.interactive())
                            .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                        
                        Button {
                            doRegister = false
                        } label: {
                            Text("Oder hier anmelden")
                        }
                        .disabled(isLoading)
                        .buttonStyle(.plain)
                    }
                    .padding(20)
                }
                
            }
            .padding(12)
            .cornerRadius(24)
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
        }
    }
}


#Preview {
    LoginPage().frame(width: 400, height: 450)
}

/*Preview Provider to display the view in Xcode
struct BatterySyncLoginView_Previews: PreviewProvider {
    static var previews: some View {
        BatterySyncLoginView()
    }
}*/


/*
struct ksjndfjks: View {
    @State var email : String
    @State private var password = ""
    
    var onLogin: (_ email: String, _ password: String) -> Void
    var onCancel: (_ x : String) -> Void
    
    @State var loginFailed = false
    @State var loading = false
    
    @ViewBuilder
    var body: some View {
        VStack {
            TextField("Benutzername / E-Mail", text: $email)
                .textFieldStyle(.roundedBorder)
                .disabled(loading)
            SecureField("Passwort", text: $password)
                .textFieldStyle(.roundedBorder)
                .disabled(loading)
            HStack {
                Button("Speichern") {
                    //saveCredentials(email: email, password: password)
                    onLogin(email, password)
                    loginFailed = false
                    loading = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        loginFailed = true
                        print("Timer abgelaufen")
                        loading = false
                    }
                }.disabled(loading)
                
                Button("Abbrechen") {
                    onCancel("")
                }
            }
            
            
            if (loginFailed) {
                Text("Login fehlgeschlagen").foregroundStyle(Color.orange)
            }
        }
        .padding()
        .frame(width: 300)
    }

}
*/
