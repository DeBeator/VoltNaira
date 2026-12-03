# VoltNaira — Testing Instructions

## Prerequisites (Flutter Client)
Ensure Flutter SDK (Dart `^3.5.0`) is installed and on your `PATH` (`/home/debeator/development/flutter/bin/flutter` in this workspace).

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Run static analysis:
   ```bash
   flutter analyze --no-fatal-infos
   ```
3. Run all Flutter unit and widget tests:
   ```bash
   flutter test
   ```
4. Build debug APK to verify Android compilation:
   ```bash
   flutter build apk --debug
   ```

## Prerequisites (Local PC FastAPI Telemetry Server)
```bash
cd telemetry_server
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/pytest -v
```

## Flutter Test Coverage (`33` passing tests across 8 files)
- `test/unit/alert_engine_test.dart` (3 tests): notification injection, `[Demo] ` prefixing & OS suppression, `notif_alerts` preference respect.
- `test/unit/energy_calculator_test.dart` (15 tests): trapezoidal integration, `maxGap` boundary, grid/battery/generator attribution, TTE state machine, Solar vs Generator cost comparison.
- `test/unit/naira_translator_test.dart` (3 tests): `batteryToNaira`, `batteryPercentToNaira`, defensive scaling, `safMinSoC` clamping.
- `test/unit/savings_provider_test.dart` (3 tests): `updateSystemProvider` lifecycle preservation, multi-day & monthly rollups, SQLite persistence.
- `test/unit/simulator_isolation_test.dart` (2 tests): `SimulatorService` current date & zero contamination of saved customer data.
- `test/unit/telemetry_storage_test.dart` (3 tests): simulated-origin rejection, deduplication, daily summary roundtrip.
- `test/unit/fusion_services_test.dart` (3 tests): `DeviceProvider` derivation/CRUD, `IntelligenceService` anomaly detection & grounded assistant reply, `TelemetryClientService` `DataOrigin.simulated` pinning.
- `test/widget/fusion_components_test.dart` (1 test): Light & Dark VoltNaira Fusion theme rendering across `EnergyOverviewCard`, `EnergyFlowDiagram`, `DataOriginBadge`, and `DeviceCard`.

## FastAPI Server Test Coverage (`5` passing tests in `telemetry_server/tests/test_server.py`)
- `GET /health`
- `GET /api/v1/telemetry/current` (`origin == "simulated"`)
- `GET /api/v1/telemetry/history` & `GET /api/v1/energy/summary`
- `GET /api/v1/devices` & `POST /api/v1/simulator/scenario` (valid + HTTP 422 validation)
- `WS /api/v1/telemetry/stream`
