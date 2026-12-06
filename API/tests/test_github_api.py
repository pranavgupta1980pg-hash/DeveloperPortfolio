#!/usr/bin/env python3
"""Unit tests for the pure parts of github_api.py.

Network calls are not tested here; the goal is to prove that the summary and
report logic is deterministic and handles missing/odd fields. Run with:

    python -m unittest discover -s tests -v
"""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import github_api  # noqa: E402


def make_user(**overrides):
    user = {
        "login": "octocat",
        "name": "The Octocat",
        "bio": "Testing things",
        "company": "@github",
        "location": "San Francisco",
        "blog": "https://github.blog",
        "public_repos": 2,
        "public_gists": 1,
        "followers": 10,
        "following": 2,
        "created_at": "2020-01-01T00:00:00Z",
        "html_url": "https://github.com/octocat",
        "avatar_url": "https://example.com/avatar.png",
    }
    user.update(overrides)
    return user


def make_repo(name="alpha", language="Python", stars=3, updated="2026-01-02T00:00:00Z", **overrides):
    repo = {
        "name": name,
        "description": f"{name} repo",
        "language": language,
        "stargazers_count": stars,
        "forks_count": 1,
        "open_issues_count": 0,
        "updated_at": updated,
        "html_url": f"https://github.com/octocat/{name}",
        "topics": ["demo"],
    }
    repo.update(overrides)
    return repo


class BuildSummaryTests(unittest.TestCase):
    def test_counts_and_totals(self):
        repos = [
            make_repo("alpha", "Python", 3),
            make_repo("beta", "Python", 5),
            make_repo("gamma", "HTML", 1),
        ]
        summary = github_api.build_summary(make_user(), repos)

        self.assertEqual(summary["username"], "octocat")
        self.assertEqual(summary["repositories"]["count"], 3)
        self.assertEqual(summary["repositories"]["total_stars"], 9)
        self.assertEqual(summary["repositories"]["total_forks"], 3)

    def test_language_counts_sorted_by_frequency(self):
        repos = [
            make_repo("a", "Python"),
            make_repo("b", "Python"),
            make_repo("c", "HTML"),
            make_repo("d", None),
        ]
        languages = github_api.build_summary(make_user(), repos)["repositories"]["languages"]
        self.assertEqual(languages, {"Python": 2, "HTML": 1})

    def test_top_repos_sorted_by_stars(self):
        repos = [
            make_repo("low", stars=1),
            make_repo("high", stars=99),
            make_repo("mid", stars=10),
        ]
        top = github_api.build_summary(make_user(), repos)["repositories"]["top_by_stars"]
        self.assertEqual([repo["name"] for repo in top], ["high", "mid", "low"])

    def test_recent_update_is_first(self):
        repos = [
            make_repo("old", updated="2024-01-01T00:00:00Z"),
            make_repo("new", updated="2026-06-01T00:00:00Z"),
        ]
        summary = github_api.build_summary(make_user(), repos)
        self.assertEqual(summary["repositories"]["most_recent_update"], "2026-06-01T00:00:00Z")
        self.assertEqual(summary["repositories"]["all"][0]["name"], "new")

    def test_empty_repositories(self):
        summary = github_api.build_summary(make_user(public_repos=0), [])
        self.assertEqual(summary["repositories"]["count"], 0)
        self.assertEqual(summary["repositories"]["languages"], {})
        self.assertIsNone(summary["repositories"]["most_recent_update"])
        self.assertEqual(summary["repositories"]["top_by_stars"], [])

    def test_missing_profile_fields_become_none(self):
        summary = github_api.build_summary(make_user(name=None, bio=None), [])
        self.assertIsNone(summary["profile"]["name"])
        self.assertIsNone(summary["profile"]["bio"])

    def test_account_age_is_calculated(self):
        summary = github_api.build_summary(make_user(created_at="2020-01-01T00:00:00Z"), [])
        self.assertIsInstance(summary["profile"]["account_age_days"], int)
        self.assertGreater(summary["profile"]["account_age_days"], 365)

    def test_invalid_created_at_does_not_crash(self):
        summary = github_api.build_summary(make_user(created_at="not-a-date"), [])
        self.assertIsNone(summary["profile"]["account_age_days"])


class RenderReportTests(unittest.TestCase):
    def test_report_contains_core_sections(self):
        summary = github_api.build_summary(make_user(), [make_repo()])
        report = github_api.render_report(summary)

        self.assertIn("# GitHub API Report - octocat", report)
        self.assertIn("## Profile", report)
        self.assertIn("## Repository summary", report)
        self.assertIn("### Languages", report)
        self.assertIn("| alpha | Python | 3 |", report)

    def test_missing_values_render_as_dash(self):
        summary = github_api.build_summary(make_user(name=None, bio=None, location=None), [])
        report = github_api.render_report(summary)
        self.assertIn("| Name | - |", report)
        self.assertIn("| Bio | - |", report)

    def test_pipe_in_description_is_escaped(self):
        self.assertEqual(github_api._md("a|b"), "a\\|b")
        self.assertEqual(github_api._md(None), "-")


class ParseArgsTests(unittest.TestCase):
    def test_default_username(self):
        args = github_api.parse_args([])
        self.assertEqual(args.username, "pranavgupta1980pg-hash")
        self.assertEqual(args.outdir, "samples")

    def test_custom_username_and_outdir(self):
        args = github_api.parse_args(["someone", "-o", "tmp"])
        self.assertEqual(args.username, "someone")
        self.assertEqual(args.outdir, "tmp")
        self.assertEqual(args.retries, 3)


if __name__ == "__main__":
    unittest.main()
