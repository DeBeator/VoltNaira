# VoltNaira Fusion — Local PC FastAPI Telemetry Test Results

## Server Verification (`telemetry_server/`)
- **Launch Command:** `.venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000`
- **Listening Socket:** `LISTEN 0.0.0.0:8000` (verified via `ss -tln`)
- **Automated Server Suite:** `.venv/bin/pytest -v` -> **5 / 5 passed** (`1.93s`)
- **Live HTTP & Validation Checks:**
  - `GET /health` -> `200 OK` (`{"status":"ok","service":"VoltNaira Telemetry Server","scenario":"normal_day","mode":"simulated"}`)
  - `GET /api/v1/telemetry/current` -> `200 OK` (`"origin":"simulated"`)
  - `GET /api/v1/telemetry/history?limit=48` -> `200 OK` (`"origin":"simulated"`)
  - `GET /api/v1/devices` -> `200 OK` (`pc-sim-inverter`, `pc-sim-solar`, `pc-sim-battery`)
  - `GET /api/v1/energy/summary` -> `200 OK` (`solar_generated_kwh`, `load_consumed_kwh`, `grid_imported_kwh`, `origin="simulated"`)
  - `POST /api/v1/simulator/scenario` (`sunny_peak`, `normal_day`) -> `200 OK`; invalid scenario -> `422 Unprocessable Entity` (verified in pytest)

## PC-to-Phone Connection Results (`SM-A055F` `192.168.1.105` <-> PC `192.168.1.178`)
1. **Direct Wi-Fi LAN (`http://192.168.1.178:8000`) Blocked by Host Firewall (`ufw`):**
   - `ping 192.168.1.178` from phone succeeded (`4.89 ms` min RTT, 0% packet loss).
   - `toybox nc -w 2 192.168.1.178 8000` timed out (`ufw` active on host PC dropping inbound TCP `:8000`).
   - App displayed graceful error message without crashing (`29b_pc_lan_error.png`).
   - Debug manifest updated with `android:usesCleartextTraffic="true"` so once port `8000/tcp` is allowed from the local subnet (`sudo ufw allow from 192.168.1.0/24 to any port 8000`), direct Wi-Fi LAN HTTP also succeeds cleanly in debug mode.
2. **USB Host Tunnel (`adb reverse tcp:8000 tcp:8000` -> `http://127.0.0.1:8000`) — PASS Live End-to-End:**
   - Uvicorn access log confirmed live phone requests:
     - `GET /health HTTP/1.1` `200 OK`
     - `GET /api/v1/telemetry/history?limit=48` `200 OK`
     - `WebSocket /api/v1/telemetry/stream [accepted]` + open streaming
     - `POST /api/v1/simulator/scenario` (`sunny_peak`, `low_battery`) + `GET /api/v1/telemetry/current` `200 OK`
   - Phone received `30+` initial packets, updated Live Energy Flow, populated Energy `fl_chart`, triggered `[Demo] Battery Critical (19%)` on `low_battery`, increased `DEMO TODAY SAVINGS` (`₦1,080.11 -> ₦1,092.44 -> ₦3,584.62`), and preserved `Lifetime saved: ₦0.00`.
3. **Server Disconnect & Recovery Verification — PASS:**
   - Terminated PC `uvicorn` process while streaming; `TelemetryServerProvider` transitioned cleanly out of `PC Feed` into `TelemetryConnectionState.error` (`post14_dashboard_server_dropped.png`), preventing stale server status.
