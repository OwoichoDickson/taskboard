import os

import psycopg
from fastapi import FastAPI
from psycopg.rows import dict_row
from pydantic import BaseModel

DATABASE_URL = os.environ["DATABASE_URL"]


def connect():
    return psycopg.connect(DATABASE_URL, row_factory=dict_row)


with connect() as conn:
    conn.execute(
        "CREATE TABLE IF NOT EXISTS tasks (id SERIAL PRIMARY KEY, title TEXT NOT NULL)"
    )

app = FastAPI()


class Task(BaseModel):
    title: str


@app.get("/health")
def health():
    return {"status": "broken"}


@app.get("/tasks")
def list_tasks():
    with connect() as conn:
        return conn.execute("SELECT id, title FROM tasks ORDER BY id").fetchall()


@app.post("/tasks", status_code=201)
def add_task(task: Task):
    with connect() as conn:
        return conn.execute(
            "INSERT INTO tasks (title) VALUES (%s) RETURNING id, title",
            (task.title,),
        ).fetchone()
