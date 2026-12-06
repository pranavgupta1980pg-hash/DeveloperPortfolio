# Q3 — API Interaction &amp; JSON (CO3)

This folder contains real REST API responses, the `jq` extraction required by
the brief, and two reproducible clients. The GitHub Users and JSONPlaceholder
APIs are public and need no key, so every command below can be re-run.

**Captured:** 5 December 2026 · **Author:** Pranav Gupta (260160024)

## Required deliverables

| File | Contents |
|---|---|
| [`github_profile.json`](github_profile.json) | Raw `GET https://api.github.com/users/pranavgupta1980pg-hash` response. |
| [`sample_posts.json`](sample_posts.json) | 100 posts from `https://jsonplaceholder.typicode.com/posts`. |
| [`jq_output.txt`](jq_output.txt) | Exact commands, extracted output and the observed `200` / `404` status codes. |
| [`api_summary.md`](api_summary.md) | Written answers: what REST is, status codes, and a line-by-line explanation of the `jq` filter. |
| [`api_commands.sh`](api_commands.sh) | Bash pipeline using `curl` + `jq`. |
| [`api_fetch.py`](api_fetch.py) | Python standard-library client that writes the same two JSON files. |

## Reproduce with curl + jq

```bash
# Debian / Ubuntu
sudo apt install curl jq -y

# From the repository root
chmod +x API/api_commands.sh
./API/api_commands.sh
```

Or run the two required commands manually:

```bash
curl -sS -H "User-Agent: DeveloperPortfolio-Capstone" \
  https://api.github.com/users/pranavgupta1980pg-hash > API/github_profile.json

cat API/github_profile.json \
  | jq '{name:.name, repos:.public_repos, followers:.followers, joined:.created_at}'

curl -sS https://jsonplaceholder.typicode.com/posts > API/sample_posts.json
cat API/sample_posts.json | jq length
```

**Observed output**

```json
{
  "name": null,
  "repos": 2,
  "followers": 0,
  "joined": "2026-05-07T08:47:48Z"
}
```

```text
100
```

`"name": null` is accurate: the public GitHub profile has no display name set.
The portfolio documents that instead of hiding it. It is also a useful reminder
to handle `null` before rendering API data.

## Reproduce with Python only

```bash
python API/api_fetch.py
```

This uses only `urllib` and `json`, so it works on Windows without `curl` or
`jq` installed. It prints the same four profile fields and the post count.

## HTTP status codes observed

| Code | Meaning | Evidence |
|---:|---|---|
| **200 OK** | Request succeeded; the body contains the resource. | Both `GET /users/pranavgupta1980pg-hash` and `GET /posts` returned 200. |
| **404 Not Found** | No resource exists at that URL. | `GET /repos/pranavgupta1980pg-hash/this-repo-does-not-exist` returned 404. |

`api_commands.sh` also prints the status codes with `curl -w`, so the check is
reproducible rather than copied from a browser.

## The jq filter

```bash
cat API/github_profile.json \
  | jq '{name:.name, repos:.public_repos, followers:.followers, joined:.created_at}'
```

`jq` parses the JSON from standard input and the filter in braces builds a new
object: the key on the left of each colon is the output name, and the expression
on the right (`.public_repos`) reads the input field. Renaming `public_repos` to
`repos` keeps the output short. For the posts array, `jq length` counts the
top-level elements.

## Bonus — a fuller GitHub client

[`github_api.py`](github_api.py) is the extended exercise: it adds the required
GitHub headers, optional `GITHUB_TOKEN` authentication, pagination through the
repositories endpoint, retries with exponential backoff, rate-limit handling,
and a derived summary + Markdown report.

```bash
python API/github_api.py
python -m unittest discover -s API/tests -v   # 13 offline tests
```

It writes to [`samples/`](samples/): `github_user.json`, `github_repos.json`,
`summary.json` and `report.md`. The raw files are kept next to the derived
summary so the transformation can be audited. This client is **additional**
evidence; the files listed under “Required deliverables” are the ones the brief
asks for.

## Files

| Path | Purpose |
|---|---|
| `github_profile.json` | Raw profile response (required). |
| `sample_posts.json` | 100 JSONPlaceholder posts (required). |
| `jq_output.txt` | Command/output transcript (required). |
| `api_summary.md` | Written analysis (required). |
| `api_commands.sh` | curl + jq pipeline (required). |
| `api_fetch.py` | Python-only client (required). |
| `github_api.py` | Extended client with pagination, retries and summary. |
| `samples/` | Output of `github_api.py`: raw user/repos JSON, summary and report. |
| `tests/test_github_api.py` | 13 offline unit tests for the summary/report logic. |

## Evidence

![Q3 — curl and jq output](../Screenshots/api_demo.png)

> **Security:** no token is stored in this repository. `github_api.py` reads
> `GITHUB_TOKEN` from the environment, never prints it, and only calls public
> read-only endpoints.
