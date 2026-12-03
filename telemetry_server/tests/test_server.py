from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_health_endpoint() -> None:
    resp = client.get("/health")
    assert resp.status_code == 200
    body = resp.json()
    assert body["status"] == "ok"
    assert body["mode"] == "simulated"


def test_current_telemetry_marks_simulated_origin() -> None:
    resp = client.get("/api/v1/telemetry/current")
    assert resp.status_code == 200
    body = resp.json()
    assert body["origin"] == "simulated"
    assert 0.0 <= body["battery_percent"] <= 100.0
    assert body["source"] in {"solar", "battery", "grid"}


def test_history_and_summary_endpoints() -> None:
    hist = client.get("/api/v1/telemetry/history?limit=12")
    assert hist.status_code == 200
    hist_body = hist.json()
    assert hist_body["origin"] == "simulated"
    assert len(hist_body["readings"]) == 12

    summary = client.get("/api/v1/energy/summary")
    assert summary.status_code == 200
    sum_body = summary.json()
    assert sum_body["origin"] == "simulated"
    assert sum_body["reading_count"] >= 12


def test_devices_and_scenario_switch() -> None:
    devs = client.get("/api/v1/devices")
    assert devs.status_code == 200
    assert len(devs.json()["devices"]) >= 3

    scen = client.post(
        "/api/v1/simulator/scenario",
        json={"scenario": "harmattan_haze"},
    )
    assert scen.status_code == 200
    assert scen.json()["scenario"] == "harmattan_haze"

    invalid = client.post(
        "/api/v1/simulator/scenario",
        json={"scenario": "invalid_mode"},
    )
    assert invalid.status_code == 422


def test_websocket_stream() -> None:
    with client.websocket_connect("/api/v1/telemetry/stream") as ws:
        payload = ws.receive_json()
        assert "reading" in payload
        assert payload["reading"]["origin"] == "simulated"
