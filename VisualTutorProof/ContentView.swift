import MWDATCore
import SwiftUI

struct ContentView: View {
    private let buildNumber = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "unknown"
    @State private var registration = Wearables.shared.registrationState
    @State private var devices: [DeviceIdentifier] = []
    @State private var permission = "Not checked"
    @State private var message = "Ready to connect"

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "eyeglasses").font(.system(size: 48))
            Text("Visual Tutor").font(.largeTitle.bold())
            Text("Meta registration proof · Build \(buildNumber)")
            Text("Registration: \(registration.description)")
            Text("Glasses found: \(devices.count)")
            ForEach(devices, id: \.self) { id in
                if let device = Wearables.shared.deviceForIdentifier(id) {
                    Text("Glasses: \(device.name) · \(device.compatibility().displayString)")
                }
            }
            Text("Camera permission: \(permission)")
            Text(message).multilineTextAlignment(.center).foregroundStyle(.secondary)
            Button("Connect glasses") {
                Task {
                    do {
                        try await Wearables.shared.startRegistration()
                        message = "Complete the connection in Meta AI."
                    } catch {
                        message = "Registration error: \(error.localizedDescription)"
                    }
                }
            }.buttonStyle(.borderedProminent).disabled(registration == .registering || registration == .registered)
            Button("Request camera permission") {
                Task {
                    do {
                        let result = try await Wearables.shared.requestPermission(.camera)
                        permission = result == .granted ? "Granted" : "Denied"
                    } catch {
                        message = "Camera permission error: \(error.localizedDescription)"
                    }
                }
            }.disabled(registration != .registered)
            Button("Check camera permission") {
                Task {
                    do {
                        let result = try await Wearables.shared.checkPermissionStatus(.camera)
                        permission = result == .granted ? "Granted" : "Denied"
                    } catch {
                        message = "Camera permission error: \(error.localizedDescription)"
                    }
                }
            }.disabled(registration != .registered)
        }
        .padding()
        .task {
            devices = Wearables.shared.devices
            for await state in Wearables.shared.registrationStateStream() {
                registration = state
            }
        }
        .task {
            for await currentDevices in Wearables.shared.devicesStream() {
                devices = currentDevices
            }
        }
    }
}
