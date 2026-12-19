import pytest

import app


@pytest.fixture
def client(tmp_path, monkeypatch):
    # app.py reads its config once, at import. Point the counter at a fresh
    # temporary file and make sure no database is configured.
    monkeypatch.setattr(app, "COUNTER_FILE", tmp_path / "visits.txt")
    monkeypatch.setattr(app, "DATABASE_URL", None)
    return app.app.test_client()


def test_health_says_ok(client):
    r = client.get("/health")
    assert r.status_code == 200
    assert r.get_data(as_text=True) == "ok\n"


def test_ready_without_a_database_uses_the_file(client):
    r = client.get("/ready")
    assert r.status_code == 200
    assert r.get_json()["ready"] is True
    assert r.get_json()["store"].startswith("file:")


def test_visits_counts_up(client):
    assert client.get("/visits").get_json() == {"visits": 1, "store": "file"}
    assert client.get("/visits").get_json() == {"visits": 2, "store": "file"}


def test_visits_continues_from_the_existing_file(client):
    app.COUNTER_FILE.write_text("41")
    assert client.get("/visits").get_json()["visits"] == 42
