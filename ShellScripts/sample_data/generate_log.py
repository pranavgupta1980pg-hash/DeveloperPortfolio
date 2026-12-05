#!/usr/bin/env python3
"""Generate a deterministic, synthetic Apache/Nginx combined access log.

The log is not real user traffic; it exists so `log_analyzer.sh` can be
demonstrated and tested reproducibly. Re-running this file always produces
the same 180 lines because the random seed is fixed.

Usage:
    python generate_log.py            # writes access.log next to this file
"""

from __future__ import annotations

import random
from datetime import datetime, timedelta
from pathlib import Path

SEED = 42
LINES = 180
OUTPUT = Path(__file__).with_name("access.log")

IPS = [
    "93.184.216.34", "203.0.113.7", "198.51.100.23", "192.0.2.44",
    "203.0.113.91", "198.51.100.6", "192.0.2.18", "203.0.113.152",
    "198.51.100.87", "192.0.2.203", "203.0.113.33", "198.51.100.140",
    "192.0.2.77", "203.0.113.210", "198.51.100.55", "192.0.2.129",
    "203.0.113.64", "198.51.100.201",
]
IP_WEIGHTS = [14, 12, 10, 9, 8, 7, 6, 5, 4, 4, 3, 3, 2, 2, 2, 1, 1, 1]

PATHS = [
    "/", "/index.html", "/products", "/products/42", "/products/77",
    "/cart", "/checkout", "/api/orders", "/api/orders/1001",
    "/api/products?page=2", "/login", "/register", "/about",
    "/static/css/app.css", "/static/js/app.js", "/favicon.ico",
    "/health", "/search?q=shoes", "/orders/8842", "/docs/api",
]
PATH_WEIGHTS = [18, 8, 14, 10, 6, 6, 5, 9, 5, 4, 4, 3, 2, 5, 5, 6, 3, 4, 3, 2]

METHODS = ["GET"] * 8 + ["POST"] * 2
USERS_AGENTS = [
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131.0 Safari/537.36",
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/130.0 Safari/537.36",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_6) AppleWebKit/605.1.15 Safari/605.1.15",
    "curl/8.9.1",
    "python-requests/2.32.3",
]

# status -> (weight, typical response size range)
STATUS = [
    (200, 62), (201, 4), (204, 2), (301, 5), (302, 3),
    (304, 4), (400, 3), (401, 2), (403, 5), (404, 7), (500, 2), (502, 1),
]

random.seed(SEED)
now = datetime(2026, 12, 4, 0, 2, 11)
lines: list[str] = []

for _ in range(LINES):
    now += timedelta(minutes=random.randint(2, 9), seconds=random.randint(0, 59))

    ip = random.choices(IPS, weights=IP_WEIGHTS, k=1)[0]
    method = random.choice(METHODS)
    path = random.choices(PATHS, weights=PATH_WEIGHTS, k=1)[0]
    status = random.choices([s for s, _ in STATUS], weights=[w for _, w in STATUS], k=1)[0]

    if status in (301, 302):
        size = random.randint(0, 120)
    elif status in (204, 304):
        size = 0
    elif status >= 500:
        size = random.randint(180, 900)
    else:
        size = random.randint(900, 14_000)

    ua = random.choice(USERS_AGENTS)
    stamp = now.strftime("%d/%b/%Y:%H:%M:%S +0000")
    lines.append(f'{ip} - - [{stamp}] "{method} {path} HTTP/1.1" {status} {size} "-" "{ua}"')

OUTPUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"Wrote {len(lines)} lines to {OUTPUT}")
