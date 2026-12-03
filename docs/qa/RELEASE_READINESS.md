# VoltNaira Fusion — Release & Award Demonstration Readiness

## Assessment: **READY FOR CONTROLLED AWARD DEMONSTRATION** (Not Yet Production App-Store Release)

### Safe & Strong to Demonstrate
1. **Complete Visual & Theme Architecture:** Light Ivory and Dark Charcoal VoltNaira Fusion themes switching instantaneously in Settings/Onboarding across all 5 main destinations (`Home`, `Energy`, `Intelligence`, `Devices`, `Profile`) and sub-screens.
2. **Live Energy Flow & Telemetry Streaming:** Connect Samsung device via `adb reverse tcp:8000 tcp:8000` (`http://127.0.0.1:8000`) — or Wi-Fi LAN after allowing port `8000/tcp` in `ufw` — to stream live FastAPI simulated telemetry (`Normal Day`, `Sunny Peak`, `Harmattan Haze`, `High Load`, `Grid Outage`, `Low Battery`), populate `fl_chart`, and fire `[Demo]` critical alerts live.
3. **Deterministic Math & Strict Demo/Real Data Isolation:**
   - Demonstrate adding a real manual reading (`DataOrigin.manual`), exiting/disconnecting Demo Mode, and cold-restarting the app to prove customer SQLite records persist intact (`Lifetime saved`) while simulated demo numbers (`₦3,584.62`) never pollute financial savings.
   - Show the single-reading invariant (`1 point -> 0.00 kWh`) and accurate DisCo tariff (`₦209.50/kWh`) vs fuel generator cost (`₦652.80/kWh`) comparison.
4. **Honest Diagnostics & Prototype AI:** Showcase the grounded prototype Energy Assistant (`How long will my battery last?`), daytime clear-sky / Open-Meteo irradiance forecast curve, and explicit `Unknown (No BMS)` / `Unavailable` sensor transparency.

### What Must Be Explained Honestly (And Never Claimed)
- **Telemetry Source:** Explain that live streaming comes from the **Local PC FastAPI Telemetry Simulator** (`DataOrigin.simulated`) or customer **Manual Readings** (`DataOrigin.manual`), while hardware RS485/Modbus/MQTT dongle drivers are planned next.
- **AI Engine:** Describe VoltNaira Intelligence as a **Deterministic Prototype** grounded on live/manual readings and profile parameters with a swappable backend contract (`EnergyAssistantBackend`) ready for cloud LLM integration.
- **Auth & Installers:** Present onboarding auth as **Local Device Profile Storage** and the installers screen as a **Sample Partner Directory**.

### Production Release Blockers (Post-Demo Roadmap)
1. Provision FastAPI/PostgreSQL production backend & HTTPS API authentication (Firebase Auth / JWT) instead of local-only credentials.
2. Build hardware gateway integration (MQTT / Modbus RTU/TCP / vendor cloud bridges) for true `DataOrigin.real` + BMS SoH/temperature telemetry.
3. Evaluate AOT `--release` APK performance, custom launcher adaptive icon assets (replacing default Flutter launcher icon), and clean NDK alignment (`ndkVersion = "28.2.13676358"` per Gradle warning).
