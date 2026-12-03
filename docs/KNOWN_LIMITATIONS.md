# VoltNaira — Known Limitations & Scope Boundaries

1. **Simulated vs Real Hardware Telemetry**:
   - Direct USB, RS485/Modbus, BLE, and cloud inverter dongle drivers are not implemented yet. Live streaming is provided by the **Local PC FastAPI Telemetry Server** (`DataOrigin.simulated`), alongside persistent customer **Manual Entry** (`DataOrigin.manual`).
2. **Diagnostics Sensor Availability**:
   - `DiagnosticsView` and `DeviceDetailScreen` explicitly display `Battery State of Health (SoH): Unknown (No BMS)` and `Inverter Thermal Sensor: Unavailable` rather than fabricating hardware health metrics from battery charge percent.
3. **Energy Intelligence & Assistant**:
   - `IntelligenceService` and `DeterministicPrototypeAssistantBackend` are clearly labeled as a **Deterministic Prototype**. Responses and forecasts are grounded deterministically in active telemetry, system specs, and Open-Meteo irradiance rather than an external cloud LLM API.
4. **Authentication & Installer Directory**:
   - `LoginScreen` stores profile credentials locally on device (`SharedPreferences`) with an explicit UI notice; Firebase / backend OTP delivery is not wired yet.
   - `InstallersView` presents clearly labeled sample partner listings illustrating the directory and inquiry workflow prior to live marketplace onboarding.
5. **Energy Integration & Midnight Splits**:
   - Deterministic `EnergyCalculator` integration requires >= 2 readings within the 2-hour `maxGap` window on the same calendar day (`summarizeByDay`); single instantaneous points yield `0.0 kWh`.
6. **Flutter Deprecated Material Import Info Lints**:
   - Under Flutter `3.50.1`, `flutter analyze` emits `deprecated_member_use` `info` hints on `package:flutter/material.dart` across existing and new files (kept intentionally rather than adding `package:material_ui/material_ui.dart` which conflicts with `intl: ^0.19.0`). Zero analyzer errors exist.
