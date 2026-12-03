from typing import List, Literal, Optional
from pydantic import BaseModel, Field

ScenarioName = Literal[
    "normal_day",
    "sunny_peak",
    "harmattan_haze",
    "high_consumption",
    "grid_outage",
    "low_battery",
    "generator_backup",
]


class HealthResponse(BaseModel):
    status: str = "ok"
    service: str = "VoltNaira Telemetry Server"
    scenario: str
    mode: str = "simulated"
    uptime_seconds: float


class TelemetryReading(BaseModel):
    timestamp: str
    solar_power_watts: float = Field(ge=0.0)
    load_power_watts: float = Field(ge=0.0)
    battery_percent: float = Field(ge=0.0, le=100.0)
    grid_status: bool
    grid_power_watts: float = Field(ge=0.0)
    generator_power_watts: float = Field(ge=0.0)
    battery_voltage: float = Field(gt=0.0)
    inverter_voltage: float = Field(gt=0.0)
    frequency_hz: float = Field(gt=0.0)
    source: Literal["solar", "battery", "grid"]
    origin: Literal["simulated"] = "simulated"
    scenario: str


class TelemetryHistoryResponse(BaseModel):
    readings: List[TelemetryReading]
    count: int
    origin: Literal["simulated"] = "simulated"


class SimulatedDeviceItem(BaseModel):
    id: str
    name: str
    category: str
    manufacturer: str
    model: str
    status: str = "Simulated"
    primary_metric: str


class DevicesResponse(BaseModel):
    devices: List[SimulatedDeviceItem]
    origin: Literal["simulated"] = "simulated"


class EnergySummaryResponse(BaseModel):
    date_key: str
    solar_generated_kwh: float
    load_consumed_kwh: float
    grid_imported_kwh: float
    reading_count: int
    scenario: str
    origin: Literal["simulated"] = "simulated"


class ScenarioRequest(BaseModel):
    scenario: ScenarioName


class ScenarioUpdateResponse(BaseModel):
    scenario: str
    message: str
    latest_reading: TelemetryReading
