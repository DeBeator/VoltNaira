# VoltNaira Local PC Telemetry Server

Python/FastAPI simulated telemetry server for local development and phone testing over LAN or emulator host bridge.

All generated readings carry `"origin": "simulated"` so the VoltNaira Flutter application isolates them from persistent customer `sqflite` savings logs (`DataOrigin.real` / `DataOrigin.manual`).

## Setup & Run

```bash
cd telemetry_server
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```

## Connecting from Android

- **Android Emulator:** Use `http://10.0.2.2:8000`
- **Physical Android Phone (USB):** Run `adb reverse tcp:8000 tcp:8000`, then connect to `http://127.0.0.1:8000`
- **Physical Android Phone (Same Wi-Fi LAN):** Use `http://<YOUR_PC_LAN_IP>:8000`

## Endpoints

- `GET /health`
- `GET /api/v1/telemetry/current`
- `GET /api/v1/telemetry/history?limit=48`
- `GET /api/v1/devices`
- `GET /api/v1/energy/summary`
- `POST /api/v1/simulator/scenario` (`normal_day`, `sunny_peak`, `harmattan_haze`, `high_consumption`, `grid_outage`, `low_battery`, `generator_backup`)
- `WS /api/v1/telemetry/stream`

## Tests

```bash
.venv/bin/pytest
```
