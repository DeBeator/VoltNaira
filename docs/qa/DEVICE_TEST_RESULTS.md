# VoltNaira Fusion — Physical Device Test Results

## Environment & Device Metadata
- **ADB Binary:** `/home/debeator/Android/Sdk/platform-tools/adb` (`Android Debug Bridge version 1.0.41`, `Version 37.0.3-16887417`)
- **Device Serial / Transport:** `R92X314CZ9T` (`device`, USB `1-3`)
- **Device Model:** Samsung `SM-A055F` (`a05mxx`, `720x1600` physical resolution, `300` dpi / `360dp` logical width)
- **Android OS:** Android `15` (SDK `35`)
- **Available Storage:** `1.4G` free on `/data/user/0` (`46G` / `48G` used)
- **Host Toolchain:** Flutter `3.50.1` (stable), Dart `3.14.0`, OpenJDK `17.0.21.1`, Gradle `9.5.0`, AGP `9.3.1`, Python `3.14.10`

## Installation, Permissions & Lifecycle Checks
- **APK Path:** `/home/debeator/VoltNaira/build/app/outputs/flutter-apk/app-debug.apk`
- **APK Size:** `162,745,562` bytes (baseline) -> `186,862,290` bytes (post-fix rebuild)
- **Install Command:** `adb install -r -t app-debug.apk` -> `Success` (exit `0`)
- **Granted Runtime/Install Permissions (`dumpsys package com.example.frontend`):**
  - `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `VIBRATE`, `com.google.android.c2dm.permission.RECEIVE`, `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
  - `POST_NOTIFICATIONS` declared (`granted=true` for test profile user)
- **Cold Launch Stability:**
  - App launched cleanly (`Displayed com.example.frontend/.MainActivity: +18s699ms` under debug JIT engine).
  - Process remained resident across onboarding, 5-tab switches, modal sheets, FastAPI WebSocket streaming, background/foreground wakeups, and `am force-stop` cold restart.
- **SQLite Cold Restart Persistence:**
  - After `am force-stop com.example.frontend` + cold launch, all FastAPI simulated readings (`DataOrigin.simulated`) cleared cleanly while the manual reading (`2.40 kW Solar`, `1.15 kW Load`, `78%`, `Dec 3, 8:37 PM`) restored automatically from `sqflite`.
- **Logcat Audit:**
  - `app_pid_logcat.txt` and `runtime_errors_logcat.txt` recorded zero unhandled Flutter framework exceptions, zero Dart isolate crashes, and zero `MissingPluginException` errors (`0` app errors; routine Samsung `Choreographer: Skipped 33/46 frames` warnings during debug JIT cold first-frame compilation).
