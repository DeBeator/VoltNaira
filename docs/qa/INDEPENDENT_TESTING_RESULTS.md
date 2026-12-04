# VoltNaira — Independent Testing Results

**Audit Date:** 2026-12-03 | **Branch:** `master` | **App ID / Version:** `com.example.frontend` (`0.1.0`, `versionCode = 1`)
**Sources:** `docs/qa/QA_REPORT.md`, `SCREEN_BY_SCREEN_RESULTS.md`, `DEVICE_TEST_RESULTS.md`, `TELEMETRY_TEST_RESULTS.md`, `KNOWN_ISSUES.md`, `RELEASE_READINESS.md`, `docs/qa/evidence/post_fix_flutter_analyze.log`, `docs/qa/evidence/post_fix_flutter_test.log`, and final recorded CLI build/test logs (`steps/1003/output.txt`, `steps/1007/output.txt`).

---

## 1. Final Test Counts and Results

### Flutter Automated Suite
- **Command:** `/home/debeator/development/flutter/bin/flutter test --reporter expanded`
- **Exit Code:** `0` (`00:29 +33: All tests passed!`)
- **Result:** **33 passed, 0 failed, 0 skipped** across 8 test files:
  - `test/unit/naira_translator_test.dart`: 3 passed
  - `test/unit/energy_calculator_test.dart`: 15 passed
  - `test/unit/savings_provider_test.dart`: 3 passed
  - `test/unit/simulator_isolation_test.dart`: 2 passed
  - `test/unit/telemetry_storage_test.dart`: 3 passed
  - `test/unit/alert_engine_test.dart`: 3 passed
  - `test/unit/fusion_services_test.dart`: 3 passed
  - `test/widget/fusion_components_test.dart`: 1 passed

### Python FastAPI Telemetry Server Suite (`telemetry_server/`)
- **Command:** `.venv/bin/pytest -v` (Python `3.14.10`, `pytest-9.2.0`)
- **Exit Code:** `0` (`5 passed, 1 warning in 1.93s`)
- **Result:** **5 passed, 0 failed, 0 skipped**:
  - `test_health_endpoint`: passed
  - `test_current_telemetry_marks_simulated_origin`: passed
  - `test_history_and_summary_endpoints`: passed
  - `test_devices_and_scenario_switch`: passed
  - `test_websocket_stream`: passed
- **Warning (1):** `StarletteDeprecationWarning: Using httpx with starlette.testclient is deprecated; install httpx2 instead.`

---

## 2. Exact Flutter Analyzer Findings

- **Command:** `/home/debeator/development/flutter/bin/flutter analyze --no-fatal-infos`
- **Exit Code:** `0` (ran in `36.0s`)
- **Summary:** **0 errors, 0 warnings, 76 info-level issues**:
  - **66** `deprecated_member_use`: `'package:flutter/material.dart' is deprecated` (analyzer deprecation notice observed across project imports)
  - **4** `deprecated_member_use`: `'withOpacity' is deprecated` in `lib/core/widgets/feature_tooltip.dart` (lines `30`, `85`, `87`, `102`)
  - **4** `prefer_const_constructors`: `lib/views/analytics_view.dart` (`79:23`) and `test/widget/fusion_components_test.dart` (`14`, `15`, `17`)
  - **1** `use_super_parameters`: `lib/core/routes.dart` (`17:9`)
  - **1** `unnecessary_nullable_for_final_variable_declarations`: `lib/features/sharing/savings_share_card.dart` (`202:32`)
- **Log Completeness Note:** Bare `flutter analyze` (without `--no-fatal-infos`) was not re-run after the final code edit, so its standalone exit code with those 76 `info` notices is not recorded.

---

## 3. APK Build Status, Path, and Size

- **Command:** `/home/debeator/development/flutter/bin/flutter build apk --debug`
- **Status:** **Succeeded** (exit code `0`; `Running Gradle task 'assembleDebug'... 134.6s`; `real 2m28.089s`)
- **Path:** `/home/debeator/VoltNaira/build/app/outputs/flutter-apk/app-debug.apk`
- **Exact Size:** `186862290` bytes (`179M`)
- **Build Warnings Observed:** Kotlin Gradle Plugin deprecation notices (`share_plus`, `shared_preferences_android`) and NDK version mismatch warning (`25.1.8937393` configured vs `28.2.13676358` expected by 10 plugins).
- **Release Build Note:** `--release` AOT APK was not built or tested during this QA cycle.

---

## 4. Physical-Device QA Summary

- **Device:** Samsung `SM-A055F` (ADB serial `R92X314CZ9T`), Android `15` (SDK `35`), `720x1600` (`360dp` width)
- **Install & Launch:** `adb install -r -t app-debug.apk` -> `Success`; cold launch measured `+18s699ms` (debug JIT build)
- **Permissions Verified:** `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `VIBRATE`, `RECEIVE`, `POST_NOTIFICATIONS`
- **Screen Coverage:** All **23 rows** in `SCREEN_BY_SCREEN_RESULTS.md` marked **PASS — physically verified** across `131` evidence artifacts in `docs/qa/evidence/`, including Splash, Welcome, Auth tabs/validation/verify, Theme Selection, 12-Step Hardware Setup, Home Dashboard (Light & Dark), Energy Overview & `fl_chart`, Intelligence Centre (all 4 subtabs), Devices & Device Detail, Profile, Manual Reading Sheet & Log, Analytics, Savings, Diagnostics, Alerts Inbox & Detail, Maintenance, Reports & Share Story Card, Telemetry & Connections, Installers Directory, Installer Profile & Become Vendor, Settings, Help, Leaderboard, Referral, and Simulator Panel.
- **Persistence & Stability:** SQLite cold-restart isolation verified (`2.40 kW` solar / `1.15 kW` load / `78%` battery restored while `DataOrigin.simulated` state cleared). Logcat recorded **0** Flutter/Dart exceptions (Choreographer reported debug JIT skips of `33/46 frames` during startup).

---

## 5. Telemetry Test Results (USB ADB Reverse vs. Direct Wi-Fi)

| Transport Path | Endpoint Tested | Outcome | Observed Behavior |
| :--- | :--- | :--- | :--- |
| **USB `adb reverse tcp:8000 tcp:8000`** | `http://127.0.0.1:8000` (host FastAPI on `0.0.0.0:8000`) | **PASS** | `30+` packets streamed over HTTP + WebSocket; `sunny_peak` and `low_battery` triggers fired `[Demo] Battery Critical (19%)`; Demo Savings transitioned `₦1,080.11` -> `₦1,092.44` -> `₦3,584.62` while `Lifetime saved` remained strictly `₦0.00`. |
| **Server Drop Recovery** | Stop host server mid-stream | **PASS** | App transitioned cleanly to `TelemetryConnectionState.error` without crashing (`post14_dashboard_server_dropped.png`). |
| **Direct Wi-Fi LAN** | `http://192.168.1.178:8000` from phone (`192.168.1.105`) | **BLOCKED / TIMEOUT** | ICMP `ping 192.168.1.178` succeeded (`4.89 ms`), but TCP `:8000` timed out (`toybox nc -w 2 -> Timeout`) because host `ufw` firewall blocked inbound port `8000`. App surfaced error banner (`29b_pc_lan_error.png`). |

---

## 6. Five Most Important Outstanding Issues

1. **Host `ufw` Blocks Direct Wi-Fi LAN Telemetry (`:8000`):** Direct phone-to-PC telemetry fails unless a firewall exception is added (`sudo ufw allow from 192.168.1.0/24 to any port 8000`) or USB `adb reverse` is used.
2. **Prototype / Non-Production Boundaries:** Authentication is local-only (`SharedPreferences`), installer listings are sample data, physical inverter protocols (RS485/Modbus/MQTT) and thermal/BMS SoH sensors (`Unknown`/`Unavailable`) are unintegrated, and AI features are deterministic prototype logic rather than a cloud LLM.
3. **Debug-Only APK Tested (`--release` Untested):** Only `app-debug.apk` (`179M`) was built and verified, showing `+18s699ms` debug JIT cold start and `33/46` skipped startup frames; `--release` AOT performance, ProGuard/R8 shrinking, and signing remain unverified.
4. **Minor P3 Text Ellipsizing on `360dp` Screens:** Narrow `720px` (`360dp`) viewport clips labels such as `"Check Wea..."` and `"Manage Panel Cleaning & Mainte..."` on Diagnostics, secondary subtitles on Energy tiles, and long greetings (`"Good evening, C..."`) beside the status pill on Home.
5. **Android Build & Branding Polish Required for Store Release:** Default Flutter launcher icon remains in place, and Gradle flags NDK mismatch (`25.1.8937393` vs `28.2.13676358` expected by 10 plugins) plus KGP deprecation warnings (`share_plus`, `shared_preferences_android`).

---

## 7. Honest Award-Readiness Assessment

**Verdict: READY FOR CONTROLLED AWARD DEMONSTRATION** *(Not yet ready for public App-Store / production release)*.

- **Strengths for Judging / Demo:** Zero crashes or Dart exceptions across 23 physically verified screens on Android 15 hardware, clean light/dark UI, passing unit/widget/backend suites (33/33 Flutter, 5/5 pytest), verified SQLite cold-start persistence, clear Demo Mode vs. Real Savings isolation (`Lifetime saved: ₦0.00`), and responsive live telemetry over USB `adb reverse`.
- **Required Honesty & Demo Guardrails:** Present USB `adb reverse` as the primary live-telemetry transport (or open `ufw` port `8000` beforehand), disclose upfront that inverter/server feeds use simulated prototype data, auth/installer data are local prototypes, and `--release` signing/real hardware drivers remain out of scope for production deployment.
