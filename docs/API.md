# VoltNaira — API & Telemetry Protocol Reference

## Local PC Telemetry Server (`telemetry_server/`)

The FastAPI server listens on `0.0.0.0:8000` for local emulator (`http://10.0.2.2:8000`), `adb reverse` USB (`http://127.0.0.1:8000`), or Wi-Fi LAN testing (`http://<PC_LAN_IP>:8000`).

All server readings carry `"origin": "simulated"`.

### Endpoints

1. `GET /health`
   - Returns server status (`"ok"`), active simulation scenario, `"mode": "simulated"`, and uptime.
2. `GET /api/v1/telemetry/current`
   - Advances simulator step and returns a `TelemetryReading` JSON object (`solar_power_watts`, `load_power_watts`, `battery_percent`, `grid_status`, `grid_power_watts`, `generator_power_watts`, `battery_voltage`, `inverter_voltage`, `frequency_hz`, `source`, `origin="simulated"`, `scenario`).
3. `GET /api/v1/telemetry/history?limit=48`
   - Returns recent simulated history points (`1..288`).
4. `GET /api/v1/devices`
   - Returns simulated virtual hardware items matching the simulator instance.
5. `GET /api/v1/energy/summary`
   - Returns trapezoidally integrated kWh totals (`solar_generated_kwh`, `load_consumed_kwh`, `grid_imported_kwh`).
6. `POST /api/v1/simulator/scenario`
   - Body: `{"scenario": "<name>"}` where `<name>` is one of `normal_day`, `sunny_peak`, `harmattan_haze`, `high_consumption`, `grid_outage`, `low_battery`, `generator_backup`.
7. `WS /api/v1/telemetry/stream`
   - Streams `{"reading": { ... }}` JSON frames every 2 seconds while connected.

## Weather Irradiance Integration

- `IrradianceService.fetchExpectedIrradiance(lat, lon)` queries Open-Meteo daily `shortwave_radiation_sum` and converts MJ/m^2 to peak sun hours (`radiationMj / 3.6`), falling back to `5.5` hours if offline.
