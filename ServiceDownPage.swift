//
//  ServiceDownPage.swift
//  BatterySync
//
//  Created by Jannik Klein on 04.12.25.
//

import AppKit
import SwiftUI
struct ServiceDownPage: View {

    @EnvironmentObject var stateManager: AppStateManager
    
    // This action closure is used to navigate back
    var navigateTo: (AppScreen) -> Void = { _ in
    }
    
    var body: some View {
        ZStack {
            // Content Card and Main Layout
            VStack {
                // Header
                Text("Wir haben Verbindungsprobleme zu unseren Servern.")
                    .font(.title)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.center)
                
                if (stateManager.serviceAvailabilityError != nil) {
                    Text(stateManager.serviceAvailabilityError!).font(.caption).foregroundStyle(.red)
                        .padding(.top, 6)
                }

                
                // Login Card
                VStack(alignment: .center, spacing: 20) {
                    ProgressView()
                    
                    Button {
                        stateManager.checkServiceAvailability(onSuccess: {
                            stateManager.performInitialCheck()
                        })
                    } label: {
                        Text("Erneut versuchen").padding(12).contentShape(Rectangle())
                    }
                        .buttonStyle(.plain)
                        .glassEffect(.regular.interactive())
                        .shadow(color: Color.gray.opacity(0.3) ,radius: 3)
                }
                .padding(20)
            }
            .padding(12)
            .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 24))
            .cornerRadius(24)
        }
    }
}


#Preview {
    ServiceDownPage().environmentObject(AppStateManager())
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
