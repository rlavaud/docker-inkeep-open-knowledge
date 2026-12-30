# docker-inkeep-open-knowledge

Automated Docker build wrapper for [`@inkeep/open-knowledge`](https://npmjs.com), designed for Git-backed builds (such as Arcane).

## How It Works

* **Pinned Stable Releases:** The `Dockerfile` pins `OK_VERSION` to a specific stable release.
* **Automated Updates:** A GitHub Actions workflow checks the upstream [`inkeep/openknowledge` releases](https://github.com) every 6 hours. When a new stable release is published (ignoring beta pre-releases), it updates `OK_VERSION` in the `Dockerfile` and commits the change.
* **Smart Entrypoint:** Automatically initializes `.ok` on first run, clears stale `.lock` files on restart, handles non-root `HOME` paths, trusts the mounted vault in Git (`safe.directory`), and applies custom Git commit author details.

## Quick Start (Docker Compose)

```yaml
services:
  open-knowledge:
    build:
      context: https://github.com<your-username>/docker-inkeep-open-knowledge.git
    container_name: open-knowledge
    restart: unless-stopped
    user: "1000:1000"
    ports:
      - "8080:8080"
    environment:
      PORT: 8080
      OK_BIND: 0.0.0.0
      OK_DATA_DIR: /openknowledge
      # Optional: required when running behind a reverse proxy
      OK_ALLOW_EXTERNAL: 1
      OK_EXTERNAL_URL: https://example.com
      # Optional: Git author identity for vault commits
      GIT_USER_NAME: "OpenKnowledge"
      GIT_USER_EMAIL: "openknowledge@localhost"
    volumes:
      - ./data:/openknowledge
```

## Configuration

| Variable / Arg | Default | Description |
| :--- | :--- | :--- |
| `OK_VERSION` *(Build Arg)* | `1.3.5` | Version of `@inkeep/open-knowledge` to install. |
| `PORT` | `8080` | Internal port the web server listens on. |
| `OK_BIND` | `0.0.0.0` | Network interface to bind to inside the container. |
| `OK_DATA_DIR` | `/openknowledge` | Working directory for your OpenKnowledge vault/files. |
| `GIT_USER_NAME` | `OpenKnowledge` | Fallback Git `user.name` when `.git` is present and unset. |
| `GIT_USER_EMAIL` | `openknowledge@localhost` | Fallback Git `user.email` when `.git` is present and unset. |
| `/openknowledge` *(Volume)* | — | Persistent mount point for your OpenKnowledge data. |

## Disclaimer

This is an unofficial community Docker wrapper. `@inkeep/open-knowledge` is developed and maintained by [Inkeep](https://github.com).
