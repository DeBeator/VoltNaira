# VoltNaira — Phase 1: Engineering Audit & Development Plan

**Audit Date:** 2026-12-02
**Scope:** Complete read-only audit of the VoltNaira Flutter repository (`/home/debeator/VoltNaira`). No application source files were modified.
**Verification Note:** `flutter` and `dart` CLIs are not installed on the current environment `PATH`, and no `test/` directory exists in the repository; therefore, no static analysis (`flutter analyze`) or automated tests were executed. All findings below are directly observed from reading all 45 Dart files in `lib/` plus `pubspec.yaml` and Android configuration files.

---

## 1. Existing Architecture

VoltNaira is a **client-only Flutter/Dart mobile application** (`name: frontend`, `version: 0.1.0` in `pubspec.yaml`, Dart SDK `^3.5.0`). There is **no backend codebase** in this repository and no VoltNaira server API integration.

### Directory & Layer Breakdown
- **Entrypoint & DI (`lib/main.dart`)**: Initializes `LocalNotificationService` and `ThemeNotifier`, then wraps `VoltNairaApp` in a `MultiProvider` containing:
  - `ThemeNotifier` (`ChangeNotifierProvider.value`)
  - `UserProvider` (`ChangeNotifierProvider`)
  - `SystemProvider` (`ChangeNotifierProvider`)
  - `NotificationProvider` (`ChangeNotifierProvider`)
  - `SavingsProvider` (`ChangeNotifierProxyProvider<SystemProvider, SavingsProvider>`)
  - `SimulatorService` (`ChangeNotifierProxyProvider3<SystemProvider, NotificationProvider, SavingsProvider, SimulatorService>`)
- **Models (`lib/models/`)**: `EnergyReading`, `SystemProfile`, `UserProfile`, `SavingsGoal`, `AppNotification`, `Installer` / `InstallerReview`, `LeaderboardEntry`, `ReferralData`.
- **State Management (`lib/providers/`)**: `SystemProvider`, `SavingsProvider`, `UserProvider`, `NotificationProvider`.
- **Services (`lib/services/` & `lib/core/services/`)**: `SimulatorService`, `AlertEngine`, `IrradianceService`, `LocalNotificationService`, `OnboardingChecklistService`, `WalkthroughService`.
- **Navigation (`lib/main.dart`, `lib/home_screen.dart`, `lib/core/routes.dart`)**:
  - `MaterialApp` defines 13 named routes starting at `initialRoute: '/onboarding'`.
  - `HomeScreen` hosts a 5-tab `PageView` + `NavigationBar`: `DashboardView` (0), `AnalyticsView` (1), `InstallersView` (2), `ProfileView` (3), and `DiagnosticsView` (4).
  - `lib/core/routes.dart` (`AppRoutes`, `PlaceholderScreen`) is unreferenced legacy code.
- **Persistence**: Exclusively local device storage via `SharedPreferences` (JSON-serialized profiles, logs, preferences) and `FlutterSecureStorage` (only for Solarman email/password in `inverter_connection_screen.dart`).
- **External Network Calls**:
  - `IrradianceService.fetchExpectedIrradiance` calls `https://api.open-meteo.com/v1/forecast` (`lib/services/irradiance_service.dart:8-22`).
  - `ProfileView._fetchFuelPrice` calls `https://api.nnpcgroup.com/fuel-price` and `https://api.energyrates.ng/ng/petrol` (`lib/views/profile_view.dart:50-60`).
- **Unused Dependencies in `pubspec.yaml`**: `http`, `google_sign_in`, `firebase_core`, and `firebase_messaging` are declared in `pubspec.yaml` (`lines 12, 19-21`) but never imported or initialized anywhere in `lib/`.

---

## 2. Existing Features & Implementation Status

| Feature | Status | Evidence / Code Reference |
| :--- | :--- | :--- |
| **Theme Switching (Light / Dark / System)** | **Implemented (Untested)** | `ThemeNotifier` (`lib/main.dart:28-49`), `AppTheme` (`lib/theme/app_theme.dart:4-45`), `ThemeSelectionScreen` (`lib/features/onboarding/theme_selection_screen.dart`), `ProfileView` (`lib/views/profile_view.dart:764-787`). |
| **3-Step Hardware Setup Wizard** | **Implemented (Untested)** | `HardwareSetupScreen` (`lib/features/auth/hardware_setup_screen.dart:14-346`) saves `SystemProfile` via `SystemProvider.saveProfile` (`line 81`) and `hardware_setup_complete` flag (`line 84`). Lacks input validation for 0/empty array or battery sizes. |
| **Dashboard Telemetry & Goals UI** | **Partially Implemented** | `DashboardView` (`lib/views/dashboard_view.dart`) renders savings, TTE, Solar vs Gen, source routing, activity feed, savings goals (`_saveGoal`, `lines 56-66`), and onboarding checklist (`_buildChecklistCard`, `lines 1221-1375`). Underlying calculations & persistence have major defects (Sections 3–5). |
| **Manual Reading Entry** | **Partially Implemented** | `ManualReadingSheet` (`lib/core/widgets/manual_reading_sheet.dart:12-268`) pushes a reading to `SystemProvider.addReading` (`lines 225-229`) and appends to `SharedPreferences` `'manual_readings'` (`lines 232-235`), which is never loaded back on startup. |
| **Local Notification Tray & Push Alerts** | **Partially Implemented** | `NotificationProvider` (`lib/providers/notification_provider.dart`), `NotificationsScreen` (`lib/features/notifications/notifications_screen.dart`), `AlertEngine` (`lib/services/alert_engine.dart`), `LocalNotificationService` (`lib/services/local_notification_service.dart`). Ignores user preference toggles (`ProfileView:244-316`) and lacks `POST_NOTIFICATIONS` permission in `AndroidManifest.xml`. |
| **Diagnostics & Maintenance Logbook** | **Partially Implemented** | Logbook CRUD persists to `SharedPreferences` `'maintenance_log'` (`lib/views/diagnostics_view.dart:128-142`). Health cards mix SoC with Battery Health (`lines 372-381`), hardcode Thermal Risk as `'Normal'` (`line 418`), and dust alerts are mathematically broken (`irradiance_service.dart:32-40`). |
| **Analytics & Load-Shedding Coach** | **Partially Implemented** | `AnalyticsView` (`lib/views/analytics_view.dart`) renders TTE donut gauge and `fl_chart` charts. Day/Week/Month filters all plot the exact same 50-point buffer; Naira battery tooltip is 100× off (`line 240`). |
| **Energy Simulator** | **Simulated** | `SimulatorService` (`lib/services/simulator_service.dart`) and `SimulatorPanelScreen` (`lib/features/dev/simulator_panel_screen.dart`), hidden behind long-press on `'VoltNaira v0.1.0'` (`lib/views/profile_view.dart:859-864`). Directly pollutes real savings & alerts and uses hardcoded `2026-06-14` timestamps. |
| **User Profile & City Editing** | **Implemented (Untested)** | `UserProvider` (`lib/providers/user_provider.dart`) + `ProfileView` (`lines 116-242`). Note: `DiagnosticsView` reads `'user_region'` (`line 94`) instead of `UserProvider.userProfile.city`. |
| **Authentication (Email/Password & Google Sign-In)** | **Simulated / Mocked** | `LoginScreen` (`lib/features/auth/login_screen.dart:58-109`) bypasses login with `// MOCK AUTH SUCCESS` and `// MOCK OAUTH SUCCESS`. Fields have no controllers or validation; "Forgot Password?" (`line 51`) is a no-op. |
| **Inverter Connection (Solarman WiFi / Victron BLE)** | **Simulated / Mocked** | `InverterConnectionScreen` (`lib/features/connection/inverter_connection_screen.dart:42-91`) uses `Future.delayed(Duration(seconds: 2))` (`lines 44, 61`), hardcoded fake Bluetooth devices (`lines 352-353`), and flips `sys.setConnected(true)` (`line 83`) with zero real network/BLE polling. |
| **Installer Directory, Vendor Onboarding & Escrow Booking** | **Simulated / Mocked** | `InstallersView` (`lib/views/installers_view.dart:18-209`) uses hardcoded `_mockInstallers`. `BecomeVendorScreen` (`lib/features/installers/become_vendor_screen.dart`) discards form inputs and mocks Flutterwave ₦5,000 payment (`lines 32-40`). `_BookingSheet` mocks Flutterwave escrow (`installers_view.dart:673-680`). |
| **Community Leaderboard, Referrals & Shareable Card** | **Simulated / Mocked** | `LeaderboardScreen` (`lib/features/community/leaderboard_screen.dart`) compares user against 15 hardcoded entries using flawed `lifetimeSavings / 30` (`line 48`). `ReferralData.load()` (`lib/models/referral_data.dart:26-30`) seeds 3 fake referrals. `ShareableSavingsCard` (`lib/features/sharing/savings_share_card.dart:31, 202`) hardcodes `2.5x` generator cost and a static QR icon. |
| **AI Intelligence & Conversational Assistant** | **Missing** | Zero LLM, forecasting, anomaly detection, or chat UI exists anywhere in the repo. |
| **Backend Services & Cloud Sync** | **Missing** | No backend API, auth tokens, cloud database, or remote telemetry ingestion exists. |
| **Automated Tests** | **Missing** | No `test/` directory exists. |

---

## 3. Critical Bugs & Technical Weaknesses

1. **CRITICAL — `ChangeNotifierProxyProvider` Recreates `SavingsProvider` on Every Update (`lib/main.dart:67-70`)**:
   - `update: (context, systemProvider, previous) => SavingsProvider(systemProvider)` ignores `previous` and constructs a brand-new `SavingsProvider` on every `SystemProvider.notifyListeners()` call.
   - Each new instance resets `_lastCalculatedSNetToday = 0.0` (`lib/providers/savings_provider.dart:11`) and triggers async `_loadSavingsData()`. When `_onSystemUpdated()` fires, `currentSNetToday - 0.0 > 0` causes **the entire `sNetToday` to be re-added to `_lifetimeSavings` on every reading**, alongside concurrent `SharedPreferences` read/write races.
2. **CRITICAL — Destructive Logout Contradicts User Prompt (`lib/views/profile_view.dart:389-403`)**:
   - The dialog states *"Your offline data and savings history will be kept on this device"*, but pressing Log Out executes `await prefs.clear()`, erasing `system_profile`, `user_profile`, `lifetime_savings_naira`, `daily_savings_log`, `app_notifications`, `maintenance_log`, and `manual_readings`.
3. **CRITICAL — Simulator Contaminates Production State & Uses Hardcoded Date (`lib/services/simulator_service.dart:23, 80, 118, 124`)**:
   - `kSimulatorEnabled = true` (`lib/main.dart:17`) is enabled in production builds.
   - `SimulatorService` injects fake readings into `SystemProvider.addReading`, corrupting persistent `lifetime_savings_naira` and triggering real OS push notifications.
   - `_simulatedTime` starts at `DateTime(2026, 6, 14, 6, 0)` (`lines 23, 97, 118`). Since `SavingsProvider.sNetToday` compares `r.timestamp` against `DateTime.now()` (`lib/providers/savings_provider.dart:101-106`), simulated readings produce **₦0.00** in `sNetToday` on any calendar day other than June 14, 2026.
   - `generateInstantDay()` (`lines 122-125`) loops 96 times synchronously calling `addReading()`, firing 96 unawaited `saveProfile()` disk writes and 96 `AlertEngine.runChecks()` calls.
4. **HIGH — Dead/Unreachable & No-Op UI Flows**:
   - `DiagnosticsView` "Book Cleaning" button (`lib/views/diagnostics_view.dart:605-608`) only shows a `SnackBar` and never switches to the Installers tab.
   - `ProfileView` `"View your listing →"` (`lib/views/profile_view.dart:706-708`) has an empty `onPressed`.
   - `LoginScreen` `"Forgot Password?"` (`lib/features/auth/login_screen.dart:51`) is empty.
   - `AnalyticsView._buildLineChart` sample-data fallback (`lib/views/analytics_view.dart:565-590`) is unreachable because `build()` returns an empty-state `Scaffold` when `readings.isEmpty` (`lines 98-148`).
5. **HIGH — Navigation & Lifecycle Issues**:
   - `VoltNairaApp` always boots to `initialRoute: '/onboarding'` (`lib/main.dart:101`), forcing already-onboarded users through Onboarding and Login on every restart.
   - `HomeScreen.didChangeDependencies()` (`lib/home_screen.dart:46-57`) re-applies `tabIndex` route arguments on every dependency change (e.g., keyboard or theme changes).
   - `NotificationsScreen` (`lib/features/notifications/notifications_screen.dart:351`) pushes a duplicate `/dashboard` route onto the navigation stack instead of returning to the root tabs.
   - Multiple `ScrollController`, `PageController`, and modal `TextEditingController` instances are never disposed (`DashboardView:30`, `AnalyticsView:24`, `DiagnosticsView:27`, `InstallersView:215`, `OnboardingScreen:11`, `BecomeVendorScreen:11`, `ManualReadingSheet:14-15`).
6. **MEDIUM — Unvalidated Network Calls & Missing Permissions**:
   - `ProfileView._fetchFuelPrice()` (`lib/views/profile_view.dart:46-77`) hits `api.nnpcgroup.com` and `api.energyrates.ng` on every profile mount with no timeout, no SSL/schema checks, and no TTL cache.
   - `AndroidManifest.xml` (`android/app/src/main/AndroidManifest.xml:1-5`) lacks `POST_NOTIFICATIONS` permission for Android 13+.
   - `AlertEngine` (`lib/services/alert_engine.dart`) completely ignores the `notif_alerts`, `notif_maint`, `notif_savings`, and `notif_booking` toggles stored by `ProfileView._showNotificationSheet` (`lib/views/profile_view.dart:244-316`).

---

## 4. Energy Calculation Problems

### 4.1 Savings Formula (`lib/providers/savings_provider.dart:94-116`)
- **Wrong time integration**:
  ```dart
  totalSavings += (r.solarWatts / 1000) * (1 / readings.length * 24) * profile.utilityTariffPerKwh;
  ```
  1. Divides 24 hours equally across `readings.length` regardless of timestamp gaps, sampling interval (`30s` vs `15m` vs manual), or multi-day readings in the 50-item buffer.
  2. A single manual reading of `1000 W` yields `1.0 * 24 * 209.50 = ₦5,028.00` instantaneously.
  3. Adding a second reading shrinks `(1 / readings.length * 24)`, causing `sNetToday` to **decrease**, which triggers `_onSystemUpdated()`'s `"New day reset"` branch (`lines 42-50`) and **double-counts `sNetToday` into `_lifetimeSavings`**.
- **Source filter bug**: Line 106 filters `r.source == "solar"`. When solar contributes alongside battery (`source == "battery"`) or when a manual reading is logged with `Grid Up` (`ManualReadingSheet:213` forces `source = 'grid'`), all solar generation is excluded from savings.
- **No avoided-generator accounting**: `sNetToday` always multiplies by `utilityTariffPerKwh`, ignoring `cGen` during grid outages (`gridStatus == false`) and ignoring whether solar actually served load / charged battery vs curtailed energy.

### 4.2 Solar vs Generator Comparison (`lib/views/dashboard_view.dart:957-968`)
- `dailyLoadKwh = (latest.loadWatts / 1000) * 24` (`line 962`) extrapolates an instantaneous load spike or idle reading to 24 hours.
- `diff = yearlyGen - yearlySolar` (`line 967`) subtracts *solar savings vs grid* (`yearlySolar`) from *24/7 generator fuel cost* (`yearlyGen`), mixing savings with cost.

### 4.3 Battery Runtime / TTE (`lib/providers/savings_provider.dart:118-130`)
- **Singularity when solar >= load**: `denominator = max(latest.loadWatts - latest.solarWatts, 1.0)` (`line 128`). When off-grid during midday (`solarWatts >= loadWatts`), denominator becomes `1.0 W`, displaying thousands of hours (e.g., `7680h 0m`) instead of `"Charging"` / `"Net Positive"`.
- **Negative TTE**: When `currentSoC < safMinSoC` (allowed in simulator line 275 or via manual entry), `tte` becomes negative and formats as negative hours/minutes (`dashboard_view.dart:1079-1081`).
- **Missing physical parameters**: No battery chemistry (LiFePO4 vs Tubular Lead-Acid Peukert losses), no inverter conversion efficiency (typically 85–92%) or inverter idle tare draw (30–80 W), no State of Health (SoH) capacity fade, and no thermal derating.

### 4.4 Unit Mismatch in Battery Naira Value (`lib/views/analytics_view.dart:240`)
- `NairaTranslator.batteryToNaira(profile, soc)` is called with `soc` on a **0–100 scale** (`latestReading.batteryPercent`), whereas `NairaTranslator.batteryToNaira` (`lib/core/utils/naira_translator.dart:10-12`) expects **0.0–1.0** (`currentSoC - profile.safMinSoC`). This inflates the displayed Naira battery value on the Analytics gauge by ~100×.

### 4.5 Solar Irradiance & Dust Detection (`lib/services/irradiance_service.dart:32-40`, `lib/services/alert_engine.dart:55-67`)
- `IrradianceService.calculateDustFactor` compares **instantaneous** `actualWatts` against a **24-hour flat average** `arrayWattage * (expectedPeakSunHours / 24) * 0.8`.
  - At night (`actualWatts == 0`), `dustFactor == 1.0` (false "Severe dust detected" alert).
  - At solar noon (`actualWatts == 0.8 * arrayWattage`), `dustFactor == 0.0` even with 50% dust loss because `0.8 > 0.183`.
- `AlertEngine` (`lines 55-67`) compares instantaneous `solarWatts` directly to `totalArrayWattage` without time-of-day or irradiance normalization, triggering false `"Panel Underperformance"` alerts every morning and late afternoon.
- `AnalyticsView` `Day`/`Week`/`Month` chips (`lib/views/analytics_view.dart:323-331`) all render the exact same 50-point list with integer array indices on the X-axis instead of time buckets.
- `DiagnosticsView` displays `currentSoC` as `"Battery Health"` (`lines 372-381`) and hardcodes `"Thermal Risk"` to `"Normal"` (`line 418`).

---

## 5. Data Persistence Problems

1. **No Telemetry History Persistence**: `SystemProvider._readings` (`lib/providers/system_provider.dart:11-45`) is purely in-memory and hard-capped at **50 readings**. Restarting the app wipes all readings (`loadProfile()` only restores `system_profile`).
2. **Orphaned Manual Readings Storage**: `ManualReadingSheet` writes to `SharedPreferences` key `'manual_readings'` (`lib/core/widgets/manual_reading_sheet.dart:232-235`), which is never read anywhere in the app.
3. **No Daily Energy / kWh Ledger**: `SavingsProvider` only persists `_lifetimeSavings` and `_dailySavingsLog` (`Map<String, double>` of Naira per `YYYY-MM-DD`). There is no persisted daily solar kWh, load kWh, grid-outage hours, or battery cycle log; `AnalyticsView` (`lines 363, 472`) attempts to back-calculate kWh by dividing historical Naira by the *current* tariff.
4. **No Data Provenance**: `EnergyReading` (`lib/models/energy_reading.dart`) lacks fields for `origin` (`simulated`, `manual`, `solarman`, `victron_ble`), `intervalSeconds` / `deltaWh`, or `id`, making it impossible to separate demo/simulator data from real household telemetry.
5. **Unscalable Storage Choice**: `SharedPreferences` is used for growing lists (`app_notifications`, `maintenance_log`, `manual_readings`, `daily_savings_log`). Time-series readings and hourly/daily aggregates belong in local SQLite (`sqflite` / `drift`) with cloud sync when a backend is added.
6. **Split Region State**: `UserProvider` stores `city` in `'user_profile'`, while `InstallersView` and `DiagnosticsView` read/write a separate `'user_region'` key in `SharedPreferences`.

---

## 6. Existing AI Capabilities

**None.** No AI, machine learning, forecasting, LLM prompting, or conversational UI exists in the codebase. Current "intelligence" consists solely of:
- Five static threshold `if` checks in `AlertEngine.runChecks` (`lib/services/alert_engine.dart:12-84`).
- Three static load-wattage thresholds in `AnalyticsView._buildLoadShedTips` (`lib/views/analytics_view.dart:715-723`).
- A single-day `shortwave_radiation_sum` lookup from Open-Meteo (`lib/services/irradiance_service.dart:7-29`).

---

## 7. Missing AI Infrastructure

To achieve the target 5-layer AI ecosystem without allowing an LLM to hallucinate electrical values:
1. **Deterministic Energy Analytics Engine** (missing): Accurate interval-based Wh/kWh integration, avoided-cost accounting (grid tariff vs generator fuel), self-consumption & battery throughput metrics, and irradiance-normalized Performance Ratio (PR).
2. **Prediction Engine** (missing): Clear-sky + Open-Meteo hourly solar irradiance forecasting (`hourly=shortwave_radiation,cloudcover,temperature_2m`), household load profiling by hour-of-day, and dynamic battery SoC trajectory / blackout survival forecasting.
3. **Anomaly Detection & Diagnostics Engine** (missing): Time-of-day & weather-normalized PV underperformance/soiling detection, phantom night-load detection, rapid SoC drop / voltage-sag health scoring, and inverter overload frequency tracking.
4. **AI Reasoning Engine** (missing): Backend orchestration layer that injects **only validated, pre-computed deterministic JSON summaries** (and tool-call outputs) into a replaceable LLM provider interface (`LLMProvider` abstraction) with strict schema validation and citation of measured metrics.
5. **Conversational Energy Assistant** (missing): In-app chat UI (contextual quick-prompts like *"How long will my battery last tonight?"*, *"Why was solar output low today?"*, *"Should I run the AC now?"*), backed by the AI Reasoning Engine.

---

## 8. Recommended Architecture

Keep the existing Flutter + `Provider` app shell and UI identity intact; refactor the faulty calculation/storage core locally and introduce a **thin, modular Python/FastAPI backend** for AI, weather/forecasting, and optional cloud sync—avoiding microservices overhead.

```text
+-------------------------------------------------------------------+
|                   Flutter Mobile App (Existing UI)                |
|  Views: Dashboard | Analytics | Diagnostics | Assistant | Profile |
|-------------------------------------------------------------------|
|  State Layer (Provider):                                          |
|   - SystemProvider (fixed lifecycle, provenance-tagged readings)  |
|   - EnergyLedgerProvider / fixed SavingsProvider (deterministic)  |
|   - DiagnosticsProvider | AssistantProvider | NotificationProvider|
|-------------------------------------------------------------------|
|  Deterministic Core (lib/domain/energy_engine.dart):              |
|   - Trapezoidal/step Wh integration   - Battery TTE & charging    |
|   - Avoided cost (DISCO vs Generator) - Clear-sky PV benchmark    |
|-------------------------------------------------------------------|
|  Local Persistence (SQLite via sqflite + SharedPreferences):      |
|   - readings (origin, ts, W, SoC, grid)                           |
|   - daily_summaries (solar_kwh, load_kwh, outage_hrs, savings_ngn)|
+---------------------------------+---------------------------------+
                                  | HTTPS JSON (Dio)
                                  v
+-------------------------------------------------------------------+
|               VoltNaira Intelligence API (FastAPI)                |
|  - /analytics/summary   (deterministic validation & rollups)      |
|  - /predictions/forecast (Open-Meteo hourly + load + SoC curve)   |
|  - /diagnostics/anomalies (PR, soiling, battery SoH heuristics)   |
|  - /assistant/chat       (AI Reasoning Engine + replaceable LLM)  |
|-------------------------------------------------------------------|
|  Replaceable LLMProvider Adapter (Gemini / OpenAI / Anthropic)    |
|  * Receives ONLY pre-computed deterministic metrics & forecasts * |
+-------------------------------------------------------------------+
```

### Architectural Principles
- **Single Source of Truth in Dart + Parity in Python**: Core energy formulas live in pure, unit-tested Dart domain classes (`EnergyCalculator`, `BatteryEstimator`, `SolarBenchmark`) so the app works reliably offline, and are mirrored/validated server-side for AI context building.
- **Strict Simulated vs Real Isolation**: Add `DataOrigin { real, manual, simulated }` to `EnergyReading` and store simulated sessions in an isolated store/flag (`isDemoMode`) so investor demos never corrupt real savings or confuse users.
- **No Microservices**: One FastAPI service with clean internal modules (`analytics/`, `prediction/`, `diagnostics/`, `reasoning/`, `llm/`), backed initially by SQLite/PostgreSQL.

---

## 9. Development Priorities Ranked by Urgency

1. **P0 — Fix State Lifecycle & Energy Math Bugs** (`main.dart`, `SavingsProvider`, `SystemProvider`, `NairaTranslator`, `DashboardView`, `AnalyticsView`):
   - Fix `ChangeNotifierProxyProvider` recreating `SavingsProvider`.
   - Replace `sNetToday` formula with timestamp-interval Wh integration (`dt <= maxGap`, split by `gridStatus` / tariff vs generator).
   - Fix `tte` (handle charging state when `solar >= load`, clamp negative values, add inverter efficiency & battery chemistry).
   - Fix `batteryToNaira` scale bug (`AnalyticsView:240`) and `SolarVsGen` formula (`DashboardView:957-968`).
2. **P0 — Fix Data Persistence & Demo/Real Isolation**:
   - Persist `EnergyReading` history and daily energy/savings summaries locally (SQLite or structured JSON store) and hydrate `SystemProvider` + `manual_readings` on boot.
   - Tag readings with `origin` (`simulated` / `manual` / `live`), fix `SimulatorService` date to `DateTime.now()` (or explicit demo date alignment), and add a visible **"Demo Mode"** badge when simulated data is active.
   - Fix `ProfileView` logout so it either keeps offline data as promised or warns accurately.
3. **P1 — Fix Diagnostics, Irradiance & Alerts Reliability**:
   - Switch `IrradianceService` to Open-Meteo `hourly` radiation + clear-sky elevation curve so PV efficiency & dust factor work at any hour of the day.
   - Stop labeling SoC as "Battery Health" and remove hardcoded `"Thermal Risk: Normal"` (show `"Unmeasured"` unless telemetry provides temperature).
   - Respect notification preference switches in `AlertEngine`, unify `city` / `user_region`, dispose leaked controllers, and wire broken buttons ("Book Cleaning", `initialRoute` bypass for returning users).
4. **P1 — Build FastAPI Intelligence Backend & AI Engines**:
   - Analytics, Prediction (hourly solar + load + SoC forecast), Anomaly Detection, and AI Reasoning Engine with replaceable `LLMProvider`.
   - Ground every LLM response in deterministic tool/context payloads (zero LLM arithmetic on kWh/₦/TTE).
5. **P1 — Conversational Energy Assistant UI**:
   - Add an Assistant entry point (FAB / header button / bottom sheet or dedicated tab action) with Nigerian-context quick prompts and transparent data citations.
6. **P2 — Polish Demo Flow & Test Suite**:
   - Add deterministic unit/widget tests for all math, state, and persistence layers; prepare repeatable investor demo presets (e.g., Lagos Band A sunny day vs Harmattan + 4hr NEPA outage).

---

## 10. Estimated Implementation Complexity

| Workstream | Complexity | Notes |
| :--- | :--- | :--- |
| **P0: Provider lifecycle, energy math, TTE, chart & unit fixes** | **Medium** | Pure Dart refactoring + fixing `MultiProvider`; high impact, low external risk. |
| **P0: Local telemetry persistence (`sqflite`) & Demo/Real isolation** | **Medium** | Clean schema (`readings`, `daily_rollups`), migration of `manual_readings`, simulator badge. |
| **P1: Hourly irradiance PV benchmark, diagnostics & UI bug cleanup** | **Medium** | Open-Meteo hourly API + solar elevation curve + controller disposal & route fixes. |
| **P1: FastAPI AI & Intelligence Service (Engines 1–4)** | **High** | New Python service, deterministic context serializer, forecast/anomaly modules, replaceable LLM adapter, auth/env config. |
| **P1: Flutter Conversational Energy Assistant UI** | **Medium** | Chat UI, typed API client (`Dio`), grounded metric cards, offline fallback. |
| **P2: Comprehensive Unit, Widget & API Test Suite** | **Medium** | Required to validate every energy formula and demo scenario reliably. |

---

## 11. Testing Strategy

1. **Dart Unit Tests (`test/unit/`) — Pure Domain & Providers**:
   - `energy_calculator_test.dart`: Single reading (must yield 0 Wh delta, not 24h), variable intervals (`30s`, `15m`, `2h` cap), midnight boundary split, `gridStatus` true vs false cost attribution, manual readings with `gridUp = true` and `solarWatts > 0`.
   - `battery_estimator_test.dart`: Discharging TTE, charging (`solar >= load`) state, `SoC <= safMinSoC` clamping (no negative TTE), chemistry/efficiency derating.
   - `solar_benchmark_test.dart`: Nighttime (`solar = 0` must NOT report 100% dust), morning/noon/evening clear-sky normalization.
   - `savings_provider_test.dart`: Verify `ChangeNotifierProxyProvider` preserves state across `SystemProvider` updates and does not double-count `sNetToday` into `lifetimeSavings`.
2. **Persistence & Isolation Tests (`test/persistence/`)**:
   - Cold-start hydration of readings & `manual_readings`.
   - Simulated readings never increment real `lifetimeSavings` or mix into real logs.
3. **Widget & Navigation Tests (`test/widget/`)**:
   - `DashboardView`, `AnalyticsView`, `DiagnosticsView`, `ManualReadingSheet`, and Assistant chat states (empty, loading, error, offline, demo mode).
4. **FastAPI Backend Tests (`backend/tests/` via `pytest`)**:
   - Deterministic analytics/forecast/anomaly unit tests.
   - AI Reasoning Engine guardrail tests (mocked `LLMProvider` verifying numeric claims match deterministic context and graceful fallback when LLM API fails/times out).
5. **Manual Demo Verification Checklist**:
   - Cold start → Setup → Connect/Manual/Demo → Instant Day & Real-Time simulation → Outage & Low Battery alerts → AI Assistant Q&A → App restart persistence check.

---

## 12. Realistic Development Plan for the Funding Deadline

Assuming a tight **3–4 week sprint** focused strictly on reliability, AI intelligence, and demo readiness (no custom hardware, no solar marketplace expansion, no enterprise B2B portal):

- **Week 1 — Foundation & Data Integrity (Flutter Core)**
  - Fix `SavingsProvider` `ProxyProvider` bug and implement pure Dart `EnergyCalculator`, `BatteryEstimator`, and `SolarBenchmark` with unit tests.
  - Add `DataOrigin` provenance (`simulated`, `manual`, `real`) + visible Demo Mode indicator; fix `SimulatorService` timestamps (`DateTime.now()`).
  - Add local persistence (`sqflite`) for `EnergyReading` and `DailyEnergySummary`; fix `manual_readings` hydration and logout behavior.
  - Fix `AnalyticsView` time-filter bucketing, `batteryToNaira` 100× bug, `DashboardView` Solar vs Gen math, controller disposals, and broken buttons.
- **Week 2 — Solar/Battery Intelligence & FastAPI Backend**
  - Upgrade `IrradianceService` to Open-Meteo hourly radiation + solar-elevation PV benchmarking; fix `DiagnosticsView` & `AlertEngine` false positives and preference checks.
  - Stand up FastAPI backend with modular **Energy Analytics Engine**, **Prediction Engine** (24h solar/load/SoC forecast), and **Anomaly Detection Engine**, plus `pytest` coverage.
- **Week 3 — AI Reasoning Engine & Conversational Assistant**
  - Implement **AI Reasoning Engine** with replaceable `LLMProvider` adapter (environment-configured API key, strict deterministic context grounding, structured recommendations).
  - Build **Conversational Energy Assistant** in Flutter (chat interface, telemetry-grounded prompt chips, forecast/diagnostic cards, offline handling).
- **Week 4 — Demo Polish, End-to-End QA & Hardening**
  - Run full Flutter unit/widget tests, `flutter analyze`, and backend `pytest` suite.
  - Build 1-click investor demo scenarios (e.g., Lagos Band A Normal Day, Harmattan Soiling Detection, 4-Hour NEPA Outage + Load-Shedding Advice) clearly marked as Demo Mode.
  - Verify cold-restart persistence, light/dark themes, and end-to-end demo script.
