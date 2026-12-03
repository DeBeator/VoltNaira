from collections import deque
from datetime import datetime, timedelta, timezone
import math
import random
from typing import Deque, List

from schemas import (
    EnergySummaryResponse,
    ScenarioName,
    SimulatedDeviceItem,
    TelemetryReading,
)


class TelemetrySimulator:
    """Physics-consistent local PC energy telemetry simulator.

    Every packet generated here carries `origin="simulated"` so the VoltNaira
    Flutter app keeps simulated server feeds cleanly isolated from saved
    customer SQLite telemetry.
    """

    def __init__(
        self,
        array_watts: float = 5000.0,
        battery_kwh: float = 9.6,
        seed: int = 42,
    ) -> None:
        self.array_watts = array_watts
        self.battery_kwh = battery_kwh
        self._rng = random.Random(seed)
        self.scenario: ScenarioName = "normal_day"
        self.battery_percent: float = 76.0
        self.history: Deque[TelemetryReading] = deque(maxlen=288)
        self._seed_initial_history()

    def _seed_initial_history(self) -> None:
        now = datetime.now(timezone.utc)
        start = now - timedelta(hours=12)
        for idx in range(25):
            ts = start + timedelta(minutes=30 * idx)
            self.history.append(self._synthesize_at(ts, dt_hours=0.5))

    def set_scenario(self, scenario: ScenarioName) -> TelemetryReading:
        self.scenario = scenario
        if scenario == "low_battery":
            self.battery_percent = min(self.battery_percent, 19.0)
        reading = self.step(dt_hours=5.0 / 3600.0)
        return reading

    def step(self, dt_hours: float = 2.0 / 3600.0) -> TelemetryReading:
        reading = self._synthesize_at(datetime.now(timezone.utc), dt_hours=dt_hours)
        self.history.append(reading)
        return reading

    def latest(self) -> TelemetryReading:
        if not self.history:
            return self.step()
        return self.history[-1]

    def get_history(self, limit: int = 48) -> List[TelemetryReading]:
        items = list(self.history)
        return items[-max(1, limit) :]

    def _synthesize_at(self, ts: datetime, dt_hours: float) -> TelemetryReading:
        # Approximate Nigerian local solar clock (UTC+1)
        local_hour = (ts.hour + 1 + ts.minute / 60.0) % 24.0
        daylight = 0.0
        if 6.0 <= local_hour <= 18.0:
            norm = (local_hour - 6.0) / 12.0
            daylight = max(0.0, math.sin(norm * math.pi)) ** 1.2

        solar_eff = 0.78
        load_base = 820.0 + 380.0 * math.sin(((local_hour - 16.0) / 24.0) * 2 * math.pi)
        grid_prob = 0.55

        if self.scenario == "sunny_peak":
            solar_eff = 0.94
            daylight = max(daylight, 0.78)
        elif self.scenario == "harmattan_haze":
            solar_eff = 0.42
        elif self.scenario == "high_consumption":
            load_base = 2850.0
        elif self.scenario == "grid_outage":
            grid_prob = 0.0
        elif self.scenario == "low_battery":
            grid_prob = 0.0
            solar_eff = 0.15
        elif self.scenario == "generator_backup":
            grid_prob = 0.0
            load_base = 1750.0

        noise = self._rng.uniform(0.95, 1.05)
        solar_watts = round(max(0.0, self.array_watts * solar_eff * daylight * noise), 1)
        load_watts = round(max(180.0, load_base * self._rng.uniform(0.92, 1.08)), 1)
        grid_status = False if grid_prob == 0.0 else ((ts.minute % 20) < 12 or self._rng.random() < grid_prob)

        gen_watts = 0.0
        grid_watts = 0.0
        if solar_watts >= load_watts * 0.95 and solar_watts > 80.0:
            source = "solar"
        elif grid_status:
            source = "grid"
            grid_watts = round(max(0.0, load_watts - solar_watts), 1)
        else:
            source = "battery"
            if self.scenario == "generator_backup":
                gen_watts = round(max(0.0, load_watts - solar_watts), 1)

        # Integrate energy delta into simulated battery SoC
        net_watts = solar_watts + grid_watts + gen_watts - load_watts
        delta_pct = ((net_watts * dt_hours) / (self.battery_kwh * 1000.0)) * 100.0
        if self.scenario == "low_battery":
            self.battery_percent = max(12.0, min(24.0, self.battery_percent + delta_pct * 0.25))
        else:
            self.battery_percent = max(10.0, min(100.0, self.battery_percent + delta_pct))

        bus_voltage = round(47.2 + (self.battery_percent / 100.0) * 6.4, 2)
        inverter_voltage = round(228.0 + self._rng.uniform(-2.0, 2.5), 1)

        return TelemetryReading(
            timestamp=ts.isoformat(),
            solar_power_watts=solar_watts,
            load_power_watts=load_watts,
            battery_percent=round(self.battery_percent, 1),
            grid_status=grid_status,
            grid_power_watts=grid_watts,
            generator_power_watts=gen_watts,
            battery_voltage=bus_voltage,
            inverter_voltage=inverter_voltage,
            frequency_hz=50.0,
            source=source,
            origin="simulated",
            scenario=self.scenario,
        )

    def get_devices(self) -> List[SimulatedDeviceItem]:
        current = self.latest()
        return [
            SimulatedDeviceItem(
                id="pc-sim-inverter",
                name="PC Simulated Hybrid Inverter",
                category="Inverter",
                manufacturer="VoltNaira Simulator",
                model="5.0 kVA Virtual Bus",
                status="Simulated",
                primary_metric=f"{current.load_power_watts:.0f} W load",
            ),
            SimulatedDeviceItem(
                id="pc-sim-solar",
                name="PC Simulated PV Array",
                category="Solar Array",
                manufacturer="VoltNaira Simulator",
                model=f"{self.array_watts / 1000:.1f} kWp Array",
                status="Simulated",
                primary_metric=f"{current.solar_power_watts:.0f} W",
            ),
            SimulatedDeviceItem(
                id="pc-sim-battery",
                name="PC Simulated LFP Bank",
                category="Battery Bank",
                manufacturer="VoltNaira Simulator",
                model=f"{self.battery_kwh:.1f} kWh 48V",
                status="Simulated",
                primary_metric=f"{current.battery_percent:.0f}% SoC",
            ),
        ]

    def get_summary(self) -> EnergySummaryResponse:
        items = list(self.history)
        solar_kwh = 0.0
        load_kwh = 0.0
        grid_kwh = 0.0
        for i in range(1, len(items)):
            t0 = datetime.fromisoformat(items[i - 1].timestamp)
            t1 = datetime.fromisoformat(items[i].timestamp)
            dt_h = max(0.0, min(2.0, (t1 - t0).total_seconds() / 3600.0))
            solar_kwh += ((items[i - 1].solar_power_watts + items[i].solar_power_watts) / 2000.0) * dt_h
            load_kwh += ((items[i - 1].load_power_watts + items[i].load_power_watts) / 2000.0) * dt_h
            grid_kwh += ((items[i - 1].grid_power_watts + items[i].grid_power_watts) / 2000.0) * dt_h

        date_key = datetime.now(timezone.utc).strftime("%Y-%m-%d")
        return EnergySummaryResponse(
            date_key=date_key,
            solar_generated_kwh=round(solar_kwh, 3),
            load_consumed_kwh=round(load_kwh, 3),
            grid_imported_kwh=round(grid_kwh, 3),
            reading_count=len(items),
            scenario=self.scenario,
            origin="simulated",
        )
