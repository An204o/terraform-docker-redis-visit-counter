"""Visit-counter service backed by Redis (hostname: redis)."""
import os

import redis
from flask import Flask, jsonify

app = Flask(__name__)
db = redis.Redis(
    host=os.environ.get("REDIS_HOST", "redis"),
    port=int(os.environ.get("REDIS_PORT", "6379")),
    socket_connect_timeout=2,
    socket_timeout=2,
    decode_responses=True,
)


@app.get("/")
def index():
    # INCR is atomic, so concurrent requests never lose updates.
    return jsonify(visits=db.incr("visits"))


@app.get("/count")
def count():
    """Read the counter without incrementing it."""
    return jsonify(visits=int(db.get("visits") or 0))


@app.get("/health")
def health():
    try:
        db.ping()
    except redis.RedisError as exc:
        return jsonify(status="unhealthy", error=str(exc)), 503
    return jsonify(status="ok")
