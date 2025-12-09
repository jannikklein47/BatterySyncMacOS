//
//  AppDelegate.swift
//  BatterySync
//
//  Created by Jannik Klein on 03.12.25.
//

import SwiftUI
import AppKit
import UserNotifications

// MARK: - Custom NS Window that can become key even if it is bordereless
class AlwaysKeyWindow : NSWindow {
    override var canBecomeMain: Bool { return true }
    override var canBecomeKey: Bool { return true }
}

// MARK: - Main Container View
struct PopupContentView: View {
    
    @EnvironmentObject var stateManager: AppStateManager

    var body: some View {
        // Use a container with a fixed size to prevent the popover from resizing
        // if the contents of the pages have different natural sizes.
        VStack {
            // Renders the correct view based on the currentScreen state
            switch stateManager.currentScreen {
            case .home:
                HomePage(navigateTo: stateManager.navigate)
                    // Use transition for a visual effect on switch
                    .transition(.opacity.animation(.easeIn(duration: 0.2)))
            case .login:
                LoginPage(navigateTo: stateManager.navigate)
                    // Use transition for a visual effect on switch
                    .transition(.opacity.animation(.easeIn(duration: 0.2)))
            case .launchCheck:
                InitialLoadingPage(navigateTo: stateManager.navigate)
                    .transition(.opacity.animation(.easeIn(duration: 0.2)))
            case .registerDevice:
                RegisterDevicePage(navigateTo: stateManager.navigate)
                    .transition(.opacity.animation(.easeIn(duration: 0.2)))
            case .serviceDown:
                ServiceDownPage(navigateTo: stateManager.navigate)
                    .transition(.opacity.animation(.easeIn(duration: 0.2)))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        // Add a smooth animation to the whole container for the transition
        .animation(.default, value: stateManager.currentScreen)
        .padding(12)
        .shadow(color: Color.gray.opacity(0.3), radius: 6)
    }
}

// MARK: - 2. Window and Status Bar Management

/// Custom Notification for closing the popover from the ContentView
extension Notification.Name {
    static let closePopover = Notification.Name("closePopover")
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {

    // Status item holds the menu bar icon
    var statusItem: NSStatusItem!
    
    // The custom window that acts as a popover
    var popupWindow: NSWindow!
    
    // Tracks the visibility state of the popup window
    var isPopoverVisible: Bool = false
    
    // Single Source of Truth: Instantiate the State Manager here
    var stateManager = AppStateManager()
    
    var mainPollingTimer : Timer? = nil
    
    var batteryMonitor = BatteryMonitor()

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        
        // --- 1. Configure the NSStatusItem (Menu Bar Icon) ---
        
        // Create a status item with a variable length
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            
            if let path = Bundle.main.path(forResource: "BatterySyncIcon", ofType: "png"),
               let fullImage = NSImage(contentsOfFile: path) {

                let resizedImage = NSImage(size: NSSize(width: 18, height: 18))
                resizedImage.lockFocus()
                fullImage.draw(in: NSRect(x: 0, y: 0, width: 18, height: 18),
                               from: NSZeroRect,
                               operation: .sourceOver,
                               fraction: 1.0)
                resizedImage.unlockFocus()

                resizedImage.isTemplate = true // or true if you want auto-tinting
                button.image = resizedImage

                print("Resized and set image")

            } else {
                print("Failed to load image")
            }
        
            button.action = #selector(togglePopover(_:))
            button.target = self
        }
        
        // --- 2. Configure the NSWindow (The Popover) ---
        
        // Create the window using SwiftUI's hosting controller
        let contentView = PopupContentView().environmentObject(stateManager)
        let hostingController = NSHostingController(rootView: contentView)
        
        // Initialize the window
        popupWindow = AlwaysKeyWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 450),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false,

        )
        popupWindow.isReleasedWhenClosed = false
        popupWindow.collectionBehavior = .moveToActiveSpace
        popupWindow.level = .popUpMenu
        popupWindow.isOpaque = false
        popupWindow.backgroundColor = .clear // Important for borderless look
        popupWindow.contentViewController = hostingController
        
        // Close the popover when the user clicks outside the window (global event monitoring)
        NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            guard let self = self, self.isPopoverVisible else { return }

            // Convert the global event location to the window's coordinate system.
            // This allows us to check if the click was *inside* the window's frame.
            // Note: The event's location is in screen coordinates, so we must check
            // if the window's frame *contains* that location in screen coordinates.
            _ = self.popupWindow.convertFromScreen(NSRect(origin: event.locationInWindow, size: .zero)).origin
            
            // Check if the event happened outside the window's frame *and* not on the status item button.
            if !self.popupWindow.frame.contains(event.locationInWindow) {
                
                // **Crucial Check:** Also make sure the click wasn't on the status item button itself.
                // If it was on the button, the togglePopover method will handle the close,
                // and we should prevent this global monitor from also closing it, which can cause issues.
                let statusButton = self.statusItem.button!
                if !statusButton.window!.frame.contains(event.locationInWindow) {
                    // Click was outside the window AND outside the status item button. Close it.
                    self.closePopover(nil)
                }
            }
        }
        
        // Listen for the internal request to close the popover from the ContentView
        NotificationCenter.default.addObserver(self, selector: #selector(closePopover(_:)), name: .closePopover, object: nil)
        
        // Start checks for user
        stateManager.checkServiceAvailability(onSuccess: {
            self.stateManager.performInitialCheck()
            
            self.startBackgroundPolling()
            
        })
        
        // Start the main loop
        startBackgroundPolling()
        
        // Request notification authorization
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted.")
                DispatchQueue.main.async {
                    UNUserNotificationCenter.current().delegate = self
                }
            } else if let error = error {
                print("Notification permission denied: \(error.localizedDescription)")
            }
        }
        
    }
    
    // MARK: - App Behavior Settings (Requirement: No Dock Icon)

    /// Hides the app from the Dock and Cmd+Tab switcher.
    func applicationDidUpdate(_ notification: Notification) {
        // This is a common way to ensure the app is configured as a Menu Bar app
        // Hides the Dock icon unless a window (other than the popover) is shown.
        NSApp.setActivationPolicy(.accessory)
    }

    // MARK: - Popover Actions

    /// Toggles the visibility of the popup window.
    @objc func togglePopover(_ sender: AnyObject?) {
        if isPopoverVisible {
            closePopover(sender)
        } else {
            showPopover(sender)
        }
    }

    /// Displays the popup window directly beneath the status item.
    func showPopover(_ sender: AnyObject?) {
        guard let button = statusItem.button else { return }

        // --- Positioning Logic (No change here) ---
        
        let buttonFrame = button.window!.frame
        let x = buttonFrame.minX - (popupWindow.frame.width / 2) + (buttonFrame.width / 2)
        let y = buttonFrame.minY - popupWindow.frame.height - 5 + 12 // 12 for the style padding
        
        
        DispatchQueue.main.async {
            self.popupWindow.alphaValue = 0.0
            self.popupWindow.setFrameOrigin(NSPoint(x: x, y: y)) // + 30 for animation
            //self.popupWindow.makeKeyAndOrderFront(nil)
            //self.popupWindow.becomeKey()
            //NSApplication.shared.activate(ignoringOtherApps: true)
            //NSApp.setActivationPolicy(.regular)
            //NSApp.activate(ignoringOtherApps: true)
            //NSRunningApplication.current.activate(options: [.activateAllWindows])
            self.popupWindow.makeKeyAndOrderFront(nil)
            //self.popupWindow.becomeKey()
            NSAnimationContext.beginGrouping()
            NSAnimationContext.current.duration = 0.3 // Set the speed (e.g., 0.2 seconds)
                
                // Animate the window to fully opaque (fade in)
            self.popupWindow.animator().alphaValue = 1.0

            NSAnimationContext.endGrouping()
            
            NSApplication.shared.activate(ignoringOtherApps: true)
            
            self.isPopoverVisible = true
            
            self.stateManager.checkServiceAvailability(onSuccess: {
                self.stateManager.refresh()
            })
        }

        
    }

    /// Hides the popup window.
    @objc func closePopover(_ sender: AnyObject?) {
        NSAnimationContext.beginGrouping()
        NSAnimationContext.current.duration = 0.3 // Set the speed (e.g., 0.2 seconds)
            
            // Animate the window to fully opaque (fade in)
        self.popupWindow.animator().alphaValue = 0.0

        NSAnimationContext.endGrouping()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.popupWindow.orderOut(nil)
            self.isPopoverVisible = false
            NSApp.setActivationPolicy(.prohibited)
        }
        
        
    }
    
    func startBackgroundPolling() {
        if (mainPollingTimer == nil) {
            DispatchQueue.main.async {
                self.stateManager.backgroundServiceRunning = true
            }
            
            mainPollingTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { _ in
                print("Main Polling Timer Triggered")
                DispatchQueue.main.async {
                    self.batteryMonitor.monitor() // Monitor the local battery
                    self.stateManager.refresh() // Refresh everything in the background
                }
                
            }
        }
    }
    
    func stopBackgroundPolling() {
        if (mainPollingTimer != nil) {
            DispatchQueue.main.async {
                self.stateManager.backgroundServiceRunning = false
                self.mainPollingTimer?.invalidate()
                self.mainPollingTimer = nil
            }
            
        }
    }
}

// MARK: - 3. Notification extension

extension AppDelegate: UNUserNotificationCenterDelegate {
    
    @MainActor
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
            completionHandler([.banner, .list, .sound])
    }
    
    @MainActor
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let identifier = response.notification.request.identifier
        print("Notification clicked with identifier: \(identifier)")
        // Handle custom actions if you set them up.
        completionHandler()
    }
}


// MARK: - 4. Application Entry Point

/// Main application structure using the AppDelegate.
@main
struct BatterySyncApp: App {
    // Inject the AppDelegate into the lifecycle
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    // The SwiftUI App body must return a WindowGroup,
    // but since we don't want a standard window, we use an EmptyView.
    var body: some Scene {
        Settings { // Use Settings instead of WindowGroup to avoid default window creation
            EmptyView()
        }
    }
}

