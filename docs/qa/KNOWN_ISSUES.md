# VoltNaira Fusion — Known Issues & Residual Scope Notes

## Fixed During QA Phase 11 (Verified on Rebuilt APK)
1. **BUG-01 (P1 — Fixed):** `TelemetryServerProvider` stayed in `TelemetryConnectionState.connected` when server died during polling fallback. Fixed via `_consecutivePollFailures >= 2` -> `TelemetryConnectionState.error`.
2. **BUG-02 (P1 — Fixed):** `AndroidManifest.xml` app label changed from `frontend` to `VoltNaira`; debug manifest (`android/app/src/debug/AndroidManifest.xml`) enabled `usesCleartextTraffic="true"` for local PC server testing without loosening release APK HTTPS policy.
3. **BUG-03 (P2 — Fixed):** `ReportsScreen` `48px` right Row overflow fixed (`Expanded`).
4. **BUG-04 (P2 — Fixed):** `InverterConnectionScreen` `32px` right Row overflow fixed (`Expanded`).
5. **BUG-05 (P2 — Fixed):** `EnergyView` `fl_chart` cubic Bezier negative dip below `0.0k` fixed (`preventCurveOverShooting: true` + `FlClipData.all()`).
6. **BUG-06 (P2 — Fixed):** `IntelligenceHeader` mid-word `"Intelligenc\ne"` wrap and `AIInsightCard` narrow squeezing fixed (`post05_intelligence_fixed.png`), plus negative net draw copy changed to `"net surplus is ... W (charging)"`.
7. **BUG-07 (P2 — Fixed):** `EnergyFlowDiagram` 360dp truncation fixed (`Offline`, `Load`, `Active`, `Gen`) (`post08_dashboard_dark_live_fixed.png`).
8. **BUG-08 (P2 — Fixed):** `ChartTimeSelector` chip clipping fixed via `showCheckmark: false`; narrow button/tile labels shortened across Energy/Savings/Devices/Settings/Help/Simulator.
9. **BUG-09 (P2 — Fixed):** `ManualReadingSheet` asymmetric date wrapping and input label clipping fixed.
10. **BUG-10 (P2 — Fixed):** Unmeasured `BatteryStatusCard` `"0h 0m"` display replaced with `"Awaiting Reading"` when `latest == null`.
11. **BUG-11 (P3 — Fixed):** `LoginScreen` `'Create Account'` tight chip shortened to `'Sign Up'`.

## Remaining Open Observations (Minor / Out-of-Scope)
1. **P3 Narrow `360dp` Button/Tile Ellipsis:**
   - In `DiagnosticsView`, `"Check Wea..."` slightly ellipsizes inside the 2-column button row (`post09_diagnostics_dark_fixed.png`) and `"Manage Panel Cleaning & Mainte..."` truncates cleanly inside `FusionSecondaryButton`.
   - In `EnergyView`, `"0.00 kWh · Today P..."` and `"0.00 kWh imported ..."` minor subtitle ellipsizing on `360dp` metric tiles (`post04_energy_fixed.png`).
   - In `DashboardView`, long names like `"Chinedu"` still show `"Good evening, C..."` when the `PC Feed`/`Demo` badge + notification bell share the single header row (`post14_dashboard_server_dropped.png`).
2. **Host Firewall Setup for Wi-Fi LAN (`ufw`):** Local Linux PC firewall blocks inbound TCP port `8000` from Wi-Fi LAN by default (`192.168.1.178:8000`). Requires `sudo ufw allow from 192.168.1.0/24 to any port 8000` for cable-free Wi-Fi LAN telemetry streaming, or use `adb reverse tcp:8000 tcp:8000` (`http://127.0.0.1:8000`).
3. **Debug Cold Startup & Frame Skip Logs:** Debug JIT builds take ~18.7s for initial cold launch on Helio G85 with minor Choreographer startup skips (`Skipped 33/46 frames`). Release (`--release`) AOT builds were not tested in this debug QA cycle.
4. **Prototype Scope Boundaries (Intentional):**
   - Local device auth only (no backend OTP/cloud auth).
   - Sample installer partner directory (no live marketplace backend).
   - Direct inverter RS485/BLE/Modbus dongles not implemented (Local PC server + Manual entry only).
   - Battery SoH & inverter temperature intentionally reported as `Unknown`/`Unavailable` without BMS hardware.
   - Energy Intelligence assistant & recommendations run via `DeterministicPrototypeAssistantBackend` (no cloud LLM connected).
