# API Interaction Summary — Q3

**Author:** Pranav Gupta · 260160024 · BCA (AI & DS), Section C  
**Repository:** <https://github.com/pranavgupta1980pg-hash/DeveloperPortfolio>  
**Captured:** 5 December 2026

## 1. What is a REST API?

A REST API (Representational State Transfer Application Programming Interface) is
a set of rules that lets two software systems exchange data over HTTP using
resources identified by URLs. Each request uses a standard method such as `GET`,
`POST`, `PUT` or `DELETE`, and each request is independent (stateless), so the
server does not need to remember the previous one. The response is commonly
JSON, which both humans and programs can read easily.

## 2. HTTP status codes observed

| Code | Meaning | What we observed |
|---:|---|---|
| **200 OK** | The request succeeded and the response body contains the requested representation. | Both `GET https://api.github.com/users/pranavgupta1980pg-hash` and `GET https://jsonplaceholder.typicode.com/posts` returned **200**, and the JSON bodies were saved locally. |
| **404 Not Found** | The server understood the request but no resource exists at that URL. | `GET https://api.github.com/repos/pranavgupta1980pg-hash/this-repo-does-not-exist` returned **404**, which is expected for a repository that has not been created. |

Other common codes worth knowing are `201 Created` after a successful `POST`,
`301 Moved Permanently` for redirects, `401 Unauthorized` for missing or bad
credentials, `403 Forbidden` when access is denied, and `500 Internal Server
Error` when the server itself fails.

## 3. The jq filter used

```bash
cat API/github_profile.json \
  | jq '{name:.name, repos:.public_repos, followers:.followers, joined:.created_at}'
```

| Part | What it does |
|---|---|
| `cat API/github_profile.json` | Reads the saved JSON response from standard input. |
| `\|` | Pipes that output into `jq`. |
| `jq '...'` | Runs the jq JSON processor with the filter inside the quotes. |
| `{ ... }` | Builds a **new JSON object** from the fields selected inside the braces. |
| `name:.name` | Creates a key called `name` and copies the value of the input field `.name` into it. |
| `repos:.public_repos` | Renames `.public_repos` to the shorter key `repos`. |
| `followers:.followers` | Selects the follower count. |
| `joined:.created_at` | Selects the account creation timestamp. |

The same pattern works for any JSON file; only the field names after the dot
need to change. For the posts array, `jq length` counts the top-level array
elements.

## 4. Actual output

```text
$ jq '{name:.name, repos:.public_repos, followers:.followers, joined:.created_at}' API/github_profile.json
{
  "name": "Pranav Gupta",
  "repos": 5,
  "followers": 0,
  "joined": "2025-09-02T11:02:46Z"
}

$ jq length API/sample_posts.json
100
```

The profile now exposes the display name **Pranav Gupta** and the repository
count, so the extraction returns useful values for every selected field. The
repository count increases automatically when `DeveloperPortfolio` is published;
re-running `API/api_commands.sh` refreshes this evidence.

## 5. Files in this folder

| File | Purpose |
|---|---|
| `github_profile.json` | Raw response from the GitHub Users API. |
| `sample_posts.json` | 100 sample posts from JSONPlaceholder. |
| `jq_output.txt` | Captured commands and their exact output, including 200/404 checks. |
| `api_commands.sh` | Reproducible curl + jq pipeline. |
| `api_fetch.py` | Standard-library Python equivalent that saves both JSON files. |
| `README.md` | Folder-level quick start. |

> **Reproduce:** `curl` and `jq` must be installed (`sudo apt install curl jq -y`).
> Then run `./API/api_commands.sh` from the repository root.
