import asyncio
import time
from fastapi import FastAPI, Query, WebSocket, WebSocketDisconnect
from fastapi.middleware.cors import CORSMiddleware

from schemas import (
    DevicesResponse,
    EnergySummaryResponse,
    HealthResponse,
    ScenarioRequest,
    ScenarioUpdateResponse,
    TelemetryHistoryResponse,
    TelemetryReading,
)
from simulator import TelemetrySimulator

app = FastAPI(
    title="VoltNaira Local PC Telemetry Server",
    description="Simulated solar/inverter telemetry generator for local VoltNaira development.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

_start_time = time.monotonic()
simulator = TelemetrySimulator()


@app.get("/health", response_model=HealthResponse)
async def health() -> HealthResponse:
    return HealthResponse(
        status="ok",
        service="VoltNaira Telemetry Server",
        scenario=simulator.scenario,
        mode="simulated",
        uptime_seconds=round(time.monotonic() - _start_time, 2),
    )


@app.get("/api/v1/telemetry/current", response_model=TelemetryReading)
async def get_current_telemetry() -> TelemetryReading:
    return simulator.step()


@app.get("/api/v1/telemetry/history", response_model=TelemetryHistoryResponse)
async def get_telemetry_history(
    limit: int = Query(default=48, ge=1, le=288),
) -> TelemetryHistoryResponse:
    readings = simulator.get_history(limit=limit)
    return TelemetryHistoryResponse(
        readings=readings,
        count=len(readings),
        origin="simulated",
    )


@app.get("/api/v1/devices", response_model=DevicesResponse)
async def get_devices() -> DevicesResponse:
    return DevicesResponse(
        devices=simulator.get_devices(),
        origin="simulated",
    )


@app.get("/api/v1/energy/summary", response_model=EnergySummaryResponse)
async def get_energy_summary() -> EnergySummaryResponse:
    return simulator.get_summary()


@app.post("/api/v1/simulator/scenario", response_model=ScenarioUpdateResponse)
async def set_simulator_scenario(req: ScenarioRequest) -> ScenarioUpdateResponse:
    reading = simulator.set_scenario(req.scenario)
    return ScenarioUpdateResponse(
        scenario=simulator.scenario,
        message=f"Switched simulated scenario to {simulator.scenario}",
        latest_reading=reading,
    )


@app.websocket("/api/v1/telemetry/stream")
async def telemetry_stream(websocket: WebSocket) -> None:
    await websocket.accept()
    try:
        while True:
            reading = simulator.step()
            await websocket.send_json({"reading": reading.model_dump()})
            await asyncio.sleep(2.0)
    except WebSocketDisconnect:
        return
