from fastapi.testclient import TestClient

from main import app

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_add_and_list_task():
    response = client.post("/tasks", json={"title": "Write tests"})
    assert response.status_code == 201
    task = response.json()
    assert task["title"] == "Write tests"
    assert task in client.get("/tasks").json()


def test_task_needs_title():
    response = client.post("/tasks", json={})
    assert response.status_code == 422
