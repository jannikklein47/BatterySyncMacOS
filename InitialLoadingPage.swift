//
//  LoginPage.swift
//  BatterySync
//
//  Created by Jannik Klein on 03.12.25.
//

import AppKit
import SwiftUI
struct InitialLoadingPage: View {

    @State var errorMessage : String? = nil
    
    // This action closure is used to navigate back
    var navigateTo: (AppScreen) -> Void = { _ in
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
                    .foregroundColor(.black.opacity(0.5))
                
                // "BatterySync" Title with Gradient
                Text("BatterySync")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    
                
                // Login Card
                VStack(alignment: .center, spacing: 20) {
                    Text("Warte auf Verbindung...")
                    ProgressView()
                    if (errorMessage != nil) {
                        Text(errorMessage!).foregroundStyle(.red)
                    }
                }
                .padding(20)
            }
            .padding(12)
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
            .cornerRadius(24)
        }.frame(width: 400)
    }
}


#Preview {
    InitialLoadingPage().frame(width: 400, height: 450)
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
