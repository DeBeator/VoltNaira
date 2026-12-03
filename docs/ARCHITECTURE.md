# VoltNaira Architecture (VoltNaira Fusion)

## Overview

VoltNaira uses a **local-first Flutter/Dart mobile client** built on the **VoltNaira Fusion** design system (`lib/core/design_system/`), paired with a **local PC Python/FastAPI simulated telemetry server** (`telemetry_server/`) for realistic development and device streaming over LAN or Android emulator bridges. No microservices are used.

```text
+-----------------------------------------------------------------------+
|                       Flutter Mobile App (`lib/`)                     |
|                                                                       |
|  VoltNaira Fusion Design System (`core/design_system/`)               |
|   - Light Ivory & Dark Charcoal themes (`ThemeExtension<FusionColors>`)
|   - Tokens: typography, 4pt spacing, radius, elevation, reduced motion|
|   - Components: EnergyFlowDiagram, Overview/Status/Form/Device/AI UI  |
|                                                                       |
|  Navigation & Screens (`home_screen.dart`, `views/`, `features/`)     |
|   - 5-Tab Shell: Home, Energy, Intelligence, Devices, Profile         |
|   - Splash -> Welcome -> Auth -> Theme -> 12-Step Guided System Setup |
|   - Analytics, Savings, Manual Readings, Diagnostics, Alerts, Reports |
|                                                                       |
|  State Layer (`providers/`)                                           |
|   - SystemProvider (_realReadings vs _simulatedReadings isolation)    |
|   - SavingsProvider (preserved across ProxyProvider updates)          |
|   - DeviceProvider (system-derived + custom device CRUD)              |
|   - IntelligenceProvider (deterministic insights, forecast, prototype) |
|   - TelemetryServerProvider (FastAPI HTTP polling + WebSocket stream) |
|   - UserProvider, NotificationProvider, ThemeNotifier                 |
|                                                                       |
|  Deterministic Domain & Local Persistence (`domain/`, `data/`)        |
|   - EnergyCalculator: trapezoidal kWh, TTE state machine, gen offset  |
|   - SqfliteTelemetryStorage: `energy_readings` & `daily_summaries`    |
+-----------------------------------------------------------------------+
                                  ^
                                  | HTTP REST + WebSocket (`DataOrigin.simulated`)
+-----------------------------------------------------------------------+
|        Local PC Python/FastAPI Telemetry Server (`telemetry_server/`) |
|   - Stateless API + stateful physics-consistent solar/battery sim     |
|   - Scenarios: normal_day, sunny_peak, harmattan_haze, grid_outage... |
+-----------------------------------------------------------------------+
```

## Data Provenance & Isolation Invariants

Every `EnergyReading` carries an explicit `DataOrigin`:
- `real`: Telemetry from a connected physical inverter/dongle (planned hardware bridge).
- `manual`: Customer-entered reading via `ManualReadingSheet`, saved persistently in `sqflite`.
- `simulated`: Synthetic readings from in-app `SimulatorService` or `TelemetryClientService` (Local PC server).

Isolation guarantees:
1. `SqfliteTelemetryStorage` rejects `DataOrigin.simulated`.
2. `TelemetryClientService.readingFromServerJson` strictly tags server packets as `DataOrigin.simulated` regardless of payload claims.
3. `SystemProvider` keeps `_realReadings` and `_simulatedReadings` separated; `SavingsProvider.lifetimeSavings`, `sNetToday`, and `sNetThisMonth` exclude simulated readings.
4. `FusionDemoModeBanner` indicates clearly when in-app Demo Mode or Local PC Demo Telemetry is active.
