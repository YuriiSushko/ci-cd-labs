import pytest
from app import app


@pytest.fixture
def client():
    with app.test_client() as client:
        yield client


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.text.strip() == "ok"


def test_unknown_route(client):
    response = client.get("/nope")
    assert response.status_code == 404