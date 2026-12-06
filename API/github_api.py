#!/usr/bin/env python3
"""GitHub REST API client for the DeveloperPortfolio API lab.

The script demonstrates the full request lifecycle:

1. build a request with the required headers (User-Agent, Accept, API version)
2. authenticate with a token when one is available
3. handle pagination through the `Link`/page pattern
4. retry transient failures with exponential backoff
5. understand rate limits and 4xx/5xx responses
6. save the raw JSON and a derived, human-readable summary

Only the Python standard library is used, so the script runs anywhere
Python 3.9+ is installed without a virtual environment.

Usage:
    python github_api.py
    python github_api.py pranavgupta1980pg-hash --outdir samples
    GITHUB_TOKEN=ghp_xxx python github_api.py --quiet

Exit codes:
    0 success
    1 network or server error
    2 invalid command-line arguments (argparse)
    4 user not found
"""

from __future__ import annotations

import argparse
import json
import os
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import quote
from urllib.request import Request, urlopen

API_ROOT = "https://api.github.com"
DEFAULT_USERNAME = "pranavgupta1980pg-hash"
USER_AGENT = "DeveloperPortfolio-API-Lab/1.0 (+https://github.com/pranavgupta1980pg-hash)"
API_VERSION = "2022-11-28"


class ApiError(RuntimeError):
    """A non-recoverable API or network error."""


class UserNotFound(ApiError):
    """The requested GitHub user does not exist (HTTP 404)."""


class RateLimitError(ApiError):
    """The unauthenticated or authenticated rate limit has been exhausted."""


def _utc_now() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds").replace("+00:00", "Z")


def _headers(token: str | None) -> dict[str, str]:
    headers = {
        "User-Agent": USER_AGENT,
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": API_VERSION,
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"
    return headers


def fetch_json(
    url: str,
    *,
    token: str | None = None,
    timeout: float = 15.0,
    retries: int = 3,
) -> tuple[Any, dict[str, str]]:
    """GET a URL and return (parsed JSON, response headers).

    Retries 5xx and connection errors with exponential backoff. Raises a
    specific exception for 404 and exhausted rate limits so the CLI can print
    a useful message instead of a traceback.
    """
    request = Request(url, headers=_headers(token), method="GET")
    last_error: Exception | None = None

    for attempt in range(retries + 1):
        try:
            with urlopen(request, timeout=timeout) as response:
                body = response.read().decode("utf-8")
                headers = {k.lower(): v for k, v in response.headers.items()}
                return json.loads(body), headers

        except HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace")
            headers = {k.lower(): v for k, v in (exc.headers or {}).items()}
            remaining = headers.get("x-ratelimit-remaining")
            reset = headers.get("x-ratelimit-reset")

            if exc.code == 404:
                raise UserNotFound(f"GitHub returned 404 for {url}") from exc

            if exc.code in (403, 429) and remaining == "0":
                when = "soon"
                if reset and reset.isdigit():
                    seconds = max(0, int(reset) - int(time.time()))
                    when = f"in {seconds // 60} min {seconds % 60} s"
                raise RateLimitError(
                    f"GitHub rate limit exhausted; resets {when}. "
                    "Authenticate with GITHUB_TOKEN to raise the limit to 5000/hour."
                ) from exc

            if exc.code == 429 or exc.code >= 500:
                last_error = ApiError(f"HTTP {exc.code} from {url}: {body[:200]}")
                if attempt < retries:
                    delay = 2**attempt
                    print(f"  retry {attempt + 1}/{retries} after HTTP {exc.code} ({delay}s)", file=sys.stderr)
                    time.sleep(delay)
                    continue
                raise last_error from exc

            raise ApiError(f"HTTP {exc.code} from {url}: {body[:300]}") from exc

        except (URLError, TimeoutError) as exc:
            last_error = ApiError(f"network error contacting {url}: {exc}")
            if attempt < retries:
                delay = 2**attempt
                print(f"  retry {attempt + 1}/{retries} after network error ({delay}s)", file=sys.stderr)
                time.sleep(delay)
                continue
            raise last_error from exc

    raise last_error or ApiError("request failed for an unknown reason")


def collect_user(
    username: str,
    *,
    token: str | None = None,
    timeout: float = 15.0,
    retries: int = 3,
    max_pages: int = 10,
) -> tuple[dict[str, Any], list[dict[str, Any]], dict[str, str]]:
    """Fetch the profile and every public repository (paginated)."""
    safe_user = quote(username, safe="")
    user, user_headers = fetch_json(
        f"{API_ROOT}/users/{safe_user}", token=token, timeout=timeout, retries=retries
    )
    if not isinstance(user, dict):
        raise ApiError("unexpected response for user profile (expected an object)")

    repos: list[dict[str, Any]] = []
    for page in range(1, max_pages + 1):
        batch, _ = fetch_json(
            f"{API_ROOT}/users/{safe_user}/repos?per_page=100&page={page}&sort=updated",
            token=token,
            timeout=timeout,
            retries=retries,
        )
        if not isinstance(batch, list):
            raise ApiError("unexpected response for repositories (expected a list)")
        repos.extend(batch)
        if len(batch) < 100:
            break

    return user, repos, user_headers


def build_summary(user: dict[str, Any], repos: list[dict[str, Any]]) -> dict[str, Any]:
    """Turn raw API objects into a small, stable summary document."""
    languages: dict[str, int] = {}
    for repo in repos:
        language = repo.get("language")
        if language:
            languages[language] = languages.get(language, 0) + 1

    sorted_languages = dict(sorted(languages.items(), key=lambda item: (-item[1], item[0])))

    def repo_row(repo: dict[str, Any]) -> dict[str, Any]:
        return {
            "name": repo.get("name"),
            "description": repo.get("description"),
            "language": repo.get("language"),
            "stars": repo.get("stargazers_count", 0),
            "forks": repo.get("forks_count", 0),
            "open_issues": repo.get("open_issues_count", 0),
            "updated_at": repo.get("updated_at"),
            "html_url": repo.get("html_url"),
            "topics": repo.get("topics", []),
        }

    by_stars = sorted(
        repos,
        key=lambda repo: (repo.get("stargazers_count", 0), repo.get("updated_at") or ""),
        reverse=True,
    )
    recently_updated = sorted(repos, key=lambda repo: repo.get("updated_at") or "", reverse=True)

    created_at = user.get("created_at")
    account_age_days = None
    if created_at:
        try:
            created = datetime.fromisoformat(created_at.replace("Z", "+00:00"))
            account_age_days = (datetime.now(timezone.utc) - created).days
        except ValueError:
            account_age_days = None

    return {
        "generated_at": _utc_now(),
        "username": user.get("login"),
        "profile": {
            "name": user.get("name"),
            "bio": user.get("bio"),
            "company": user.get("company"),
            "location": user.get("location"),
            "blog": user.get("blog"),
            "public_repos": user.get("public_repos"),
            "public_gists": user.get("public_gists"),
            "followers": user.get("followers"),
            "following": user.get("following"),
            "created_at": created_at,
            "account_age_days": account_age_days,
            "html_url": user.get("html_url"),
            "avatar_url": user.get("avatar_url"),
        },
        "repositories": {
            "count": len(repos),
            "total_stars": sum(repo.get("stargazers_count", 0) for repo in repos),
            "total_forks": sum(repo.get("forks_count", 0) for repo in repos),
            "languages": sorted_languages,
            "most_recent_update": recently_updated[0].get("updated_at") if recently_updated else None,
            "top_by_stars": [repo_row(repo) for repo in by_stars[:5]],
            "all": [repo_row(repo) for repo in recently_updated],
        },
    }


def _md(value: Any) -> str:
    """Make a value safe for a Markdown table cell."""
    if value is None or value == "":
        return "-"
    return str(value).replace("|", "\\|").replace("\n", " ")


def render_report(summary: dict[str, Any]) -> str:
    """Render the summary as a Markdown report."""
    profile = summary["profile"]
    repositories = summary["repositories"]

    lines = [
        f"# GitHub API Report - {summary['username']}",
        "",
        f"Generated: {summary['generated_at']}  ",
        f"Source: `GET /users/{summary['username']}` and `GET /users/{summary['username']}/repos`",
        "",
        "## Profile",
        "",
        "| Field | Value |",
        "|---|---|",
        f"| Name | {_md(profile['name'])} |",
        f"| Bio | {_md(profile['bio'])} |",
        f"| Location | {_md(profile['location'])} |",
        f"| Public repositories | {_md(profile['public_repos'])} |",
        f"| Followers | {_md(profile['followers'])} |",
        f"| Following | {_md(profile['following'])} |",
        f"| Account created | {_md(profile['created_at'])} |",
        f"| Account age (days) | {_md(profile['account_age_days'])} |",
        f"| Profile URL | {_md(profile['html_url'])} |",
        "",
        "## Repository summary",
        "",
        f"- Repositories returned: **{repositories['count']}**",
        f"- Total stars: **{repositories['total_stars']}**",
        f"- Total forks: **{repositories['total_forks']}**",
        f"- Most recent update: **{_md(repositories['most_recent_update'])}**",
        "",
        "### Languages",
        "",
    ]

    if repositories["languages"]:
        lines += ["| Language | Repositories |", "|---|---|"]
        lines += [f"| {lang} | {count} |" for lang, count in repositories["languages"].items()]
    else:
        lines.append("_No language metadata returned._")

    lines += [
        "",
        "### Repositories (most recently updated first)",
        "",
        "| Repository | Language | Stars | Forks | Updated | URL |",
        "|---|---|---:|---:|---|---|",
    ]
    for repo in repositories["all"]:
        lines.append(
            "| {name} | {language} | {stars} | {forks} | {updated} | {url} |".format(
                name=_md(repo["name"]),
                language=_md(repo["language"]),
                stars=repo["stars"],
                forks=repo["forks"],
                updated=_md(repo["updated_at"]),
                url=_md(repo["html_url"]),
            )
        )

    lines += [
        "",
        "---",
        "",
        "Generated by [`API/github_api.py`](../github_api.py) using the GitHub REST API v3.",
        "Raw responses are stored next to this report as `github_user.json` and `github_repos.json`.",
        "",
    ]
    return "\n".join(lines)


def write_outputs(
    outdir: Path,
    user: dict[str, Any],
    repos: list[dict[str, Any]],
    summary: dict[str, Any],
) -> dict[str, Path]:
    """Write raw JSON, summary JSON and the Markdown report."""
    outdir.mkdir(parents=True, exist_ok=True)
    paths = {
        "user": outdir / "github_user.json",
        "repos": outdir / "github_repos.json",
        "summary": outdir / "summary.json",
        "report": outdir / "report.md",
    }
    paths["user"].write_text(json.dumps(user, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    paths["repos"].write_text(json.dumps(repos, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    paths["summary"].write_text(json.dumps(summary, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    paths["report"].write_text(render_report(summary), encoding="utf-8")
    return paths


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Fetch a GitHub profile and repositories, then write a summary report.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "Examples:\n"
            "  python github_api.py\n"
            "  python github_api.py pranavgupta1980pg-hash --outdir samples\n"
            "  GITHUB_TOKEN=ghp_xxx python github_api.py --quiet\n"
        ),
    )
    parser.add_argument("username", nargs="?", default=DEFAULT_USERNAME, help="GitHub username")
    parser.add_argument("-o", "--outdir", default="samples", help="output directory (default: samples)")
    parser.add_argument("--timeout", type=float, default=15.0, help="request timeout in seconds")
    parser.add_argument("--retries", type=int, default=3, help="retries for transient failures")
    parser.add_argument("--max-pages", type=int, default=10, help="maximum repository pages (100 per page)")
    parser.add_argument(
        "--token",
        default=os.environ.get("GITHUB_TOKEN"),
        help="GitHub token; defaults to the GITHUB_TOKEN environment variable",
    )
    parser.add_argument("--quiet", action="store_true", help="suppress progress messages")
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)

    def progress(message: str) -> None:
        if not args.quiet:
            print(message, file=sys.stderr)

    progress(f"Fetching GitHub profile: {args.username}")
    try:
        user, repos, headers = collect_user(
            args.username,
            token=args.token,
            timeout=args.timeout,
            retries=args.retries,
            max_pages=args.max_pages,
        )
    except UserNotFound as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 4
    except (ApiError, ValueError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1

    summary = build_summary(user, repos)
    paths = write_outputs(Path(args.outdir), user, repos, summary)

    remaining = headers.get("x-ratelimit-remaining", "unknown")
    limit = headers.get("x-ratelimit-limit", "unknown")
    progress(f"Rate limit remaining: {remaining}/{limit}")

    profile = summary["profile"]
    print(f"User        : {summary['username']}")
    print(f"Name        : {profile['name'] or '(not set)'}")
    print(f"Public repos: {profile['public_repos']}")
    print(f"Returned    : {summary['repositories']['count']}")
    print(f"Languages   : {', '.join(summary['repositories']['languages']) or 'none'}")
    print(f"Saved to    : {paths['summary'].parent}")
    for name, path in paths.items():
        print(f"  {name:<8} {path}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
