#!/usr/bin/env python3
"""Fetch the GitHub profile and JSONPlaceholder posts used in Q3.

Author : Pranav Gupta (Roll 260160024)
Course : BCA (AI & DS), K.R. Mangalam University

Run:
    python API/api_fetch.py

The script uses only the Python standard library, so it works even when curl
or jq are not installed. It writes the same JSON files that the shell commands
in ``api_commands.sh`` produce and prints the four requested profile fields.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

USERNAME = "pranavgupta1980pg-hash"
GITHUB_URL = f"https://api.github.com/users/{USERNAME}"
POSTS_URL = "https://jsonplaceholder.typicode.com/posts"
BASE_DIR = Path(__file__).resolve().parent


def fetch_json(url: str) -> tuple[int, object]:
    """Return (status_code, decoded_json) for a GET request."""
    request = Request(
        url,
        headers={
            "User-Agent": "DeveloperPortfolio-Capstone",
            "Accept": "application/vnd.github+json",
        },
    )
    with urlopen(request, timeout=30) as response:
        return response.status, json.loads(response.read().decode("utf-8"))


def save_json(path: Path, payload: object) -> None:
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def main() -> int:
    try:
        status, profile = fetch_json(GITHUB_URL)
        save_json(BASE_DIR / "github_profile.json", profile)

        _, posts = fetch_json(POSTS_URL)
        save_json(BASE_DIR / "sample_posts.json", posts)
    except (HTTPError, URLError, TimeoutError) as exc:
        print(f"API request failed: {exc}", file=sys.stderr)
        return 1

    print(f"GitHub profile HTTP status : {status}")
    print(f"Name                       : {profile.get('name')}")
    print(f"Public repositories        : {profile.get('public_repos')}")
    print(f"Followers                  : {profile.get('followers')}")
    print(f"Joined                     : {profile.get('created_at')}")
    print(f"JSONPlaceholder posts      : {len(posts)}")
    print(f"Saved                      : {BASE_DIR / 'github_profile.json'}")
    print(f"Saved                      : {BASE_DIR / 'sample_posts.json'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
