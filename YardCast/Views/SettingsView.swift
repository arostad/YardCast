import SwiftUI
import YardCastCore

struct SettingsView: View {
    @Bindable var model: AppModel
  var onSaveToken: (String?) -> Void
    var onSelectionChanged: () -> Void

    @State private var tokenDraft = ""
    @State private var tokenDirty = false

    var body: some View {
        Form {
            Section("Tempest API") {
                SecureField("Personal access token", text: $tokenDraft)
                    .textFieldStyle(.roundedBorder)
                    .onChange(of: tokenDraft) { _, _ in tokenDirty = true }
                HStack {
                    if model.tokenConfigured {
                        Label("Token stored in Keychain", systemImage: "lock.fill")
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Token is stored only in the macOS Keychain.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Save token") {
                        let trimmed = tokenDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSaveToken(trimmed.isEmpty ? nil : trimmed)
                        tokenDirty = false
                    }
                    .disabled(!tokenDirty)
                }
            }

            Section("Connection") {
                Picker("Mode", selection: $model.connectionMode) {
                    Text("Automatic").tag(ConnectionMode.automatic)
                    Text("Local only").tag(ConnectionMode.localOnly)
                    Text("Cloud only").tag(ConnectionMode.cloudOnly)
                }
            }

            Section("Station") {
                Picker("Location", selection: $model.selectedLocationID) {
                    ForEach(model.locations) { location in
                        Text(location.displayName).tag(Optional(location.id))
                    }
                }
                .onChange(of: model.selectedLocationID) { _, _ in onSelectionChanged() }

                if !model.cloudStations.isEmpty {
                    Text("Cloud stations")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ForEach(model.cloudStations) { station in
                        Text(verbatim: "\(station.name) (ID \(station.stationID))")
                            .font(.caption)
                    }
                }
            }

            Section("LAN hubs") {
                if model.discoveredHubs.isEmpty {
                    Text("Listening on UDP port \(UDPDiscoveryStateMachine.tempestUDPPort)…")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(model.discoveredHubs) { hub in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(hub.hubSerial)
                            if !hub.deviceSerials.isEmpty {
                                Text("Devices: \(hub.deviceSerials.sorted().joined(separator: ", "))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            Section("Units") {
                Picker("System", selection: $model.unitSystem) {
                    Text("Imperial").tag(UnitSystem.imperial)
                    Text("Metric").tag(UnitSystem.metric)
                    Text("Custom").tag(UnitSystem.custom)
                }
                .onChange(of: model.unitSystem) { _, value in model.applyUnitSystem(value) }

                if model.unitSystem == .custom {
                    Picker("Temperature", selection: $model.unitPreferences.temperature) {
                        Text("Fahrenheit").tag(TemperatureUnit.fahrenheit)
                        Text("Celsius").tag(TemperatureUnit.celsius)
                    }
                    Picker("Wind", selection: $model.unitPreferences.wind) {
                        Text("mph").tag(WindUnit.milesPerHour)
                        Text("m/s").tag(WindUnit.metersPerSecond)
                        Text("km/h").tag(WindUnit.kilometersPerHour)
                        Text("Knots").tag(WindUnit.knots)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(minWidth: 460, minHeight: 520)
    }
}