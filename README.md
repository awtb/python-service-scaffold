# 🧱 Python Service Scaffold

[![Copier](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/copier-org/copier/master/img/badge/badge-grayscale-inverted-border-orange.json)](https://github.com/copier-org/copier)
![Version](https://img.shields.io/badge/version-0.2.0-blue)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

Minimal Python service generator. Only selected blocks appear in the output — no hidden architecture, no magic.

## Agentic Development

Every generated project includes an `AGENTS.md` — the rules its code follows: feature package shape, use cases and transactions, dependency direction, typing, errors, logging. A second `tests/AGENTS.md` covers the test suite. AI coding agents (Claude Code, Codex, Cursor, etc.) pick them up without any manual setup, and the same rules are enforced by tooling where they can be: ruff, strict mypy and import-linter contracts run behind one `just lint`.

## Blocks

| Type | Options |
|---|---|
| **runtimes** | CLI (always), HTTP API (FastAPI), workers (TaskIQ + RabbitMQ), stream (FastStream + Redis), Telegram bot (aiogram, via the API webhook) |
| **integrations** | PostgreSQL (SQLAlchemy + Alembic), Redis |
| **components** | Jinja2 templating |
| **features** | users + auth (requires PostgreSQL) |
| **tooling** | ruff, mypy, import-linter, pre-commit, commitizen (always); integration tests on Testcontainers (default) |

Dependencies are wired with [dishka](https://dishka.readthedocs.io/): one container, used by every runtime.

## Generated Structure

Example: HTTP API + PostgreSQL + users feature.

```
my-service/
├── AGENTS.md                        # conventions for humans and AI agents
├── Dockerfile
├── compose.dev.yml
├── justfile
├── pyproject.toml                   # deps + ruff, mypy, import-linter, pytest config
├── alembic.ini
├── migrations/                      # present when PostgreSQL is enabled
│   └── versions/
│       └── 2026-12-21_3f2a9c1d7b4e_create_users_table.py
├── tools/                           # repository checks run by `just lint`
├── src/my_service/
│   ├── cli.py                       # single entry point: python -m my_service <command>
│   ├── config.py                    # settings
│   ├── di/                          # dishka container and providers
│   ├── features/
│   │   ├── auth/
│   │   └── users/
│   │       ├── dto.py               # frozen dataclasses crossing the boundary
│   │       ├── protocols.py         # interfaces this feature declares
│   │       ├── infra/               # models.py (ORM), repo.py, other implementations
│   │       └── use_cases/           # one file per scenario, Command/Query beside it
│   ├── integrations/                # vendor clients
│   ├── platform/                    # logging, metrics, db
│   │   └── db/                      # declarative Base, session, unit of work, model registry
│   ├── shared/                      # DomainError tree, BaseRepository, PartialUpdateDTO
│   └── api/                         # FastAPI app
│       ├── app.py  boot.py  errors.py  auth.py
│       ├── middleware/
│       ├── routers/
│       └── schemas/
└── tests/
    ├── AGENTS.md                    # test rules
    ├── conftest.py
    ├── fixtures/                    # containers, database, di, http
    ├── factories/                   # Polyfactory factories per feature
    └── test_features/               # one package per feature
```

Other blocks add `workers/` (TaskIQ brokers and tasks), `stream/` (FastStream subscribers), `bot/` (aiogram routers) next to `api/`, and `platform/redis`, `platform/taskiq`, `platform/templating`.

## Quick Start

```bash
copier copy gh:awtb/python-service-scaffold my-service
cd my-service
git init && just install
```

The generated `README.md` takes it from there.

## Common Variants

| Variant | API | Workers | Stream | Bot | Redis | PG | Users |
|---|---|---|---|---|---|---|---|
| CLI only | — | — | — | — | — | — | — |
| API + PostgreSQL | ✓ | — | — | — | — | ✓ | opt |
| API + workers | ✓ | ✓ | — | — | — | — | — |
| API + Telegram | ✓ | — | — | ✓ | — | — | — |
| Stream + Redis | — | — | ✓ | — | ✓ | — | — |

<details>
<summary>Example commands</summary>

```bash
# CLI only
copier copy \
  -d project_slug='cli-service' \
  -d include_http_runtime=false \
  gh:awtb/python-service-scaffold cli-service

# API + PostgreSQL + users
copier copy \
  -d project_slug='users-service' \
  -d include_http_runtime=true \
  -d include_postgresql_integration=true \
  -d include_users_feature=true \
  gh:awtb/python-service-scaffold users-service

# API + TaskIQ workers
copier copy \
  -d project_slug='jobs-service' \
  -d include_http_runtime=true \
  -d include_workers_runtime=true \
  gh:awtb/python-service-scaffold jobs-service
```
</details>

## Defaults

Enabled by default: CLI, HTTP API, tests.  
Everything else is opt-in. Blocks that need another block (Telegram bot → API, stream → Redis, users → PostgreSQL) are only asked about when it is selected.

## Versioning

The scaffold itself is versioned with SemVer.

- The current scaffold version lives in `VERSION`
- Release tags should use the `vX.Y.Z` format
- `just version` prints the current scaffold version

When you want to generate a project from a specific scaffold release, pin the tag explicitly:

```bash
copier copy --vcs-ref v0.2.0 gh:awtb/python-service-scaffold my-service
```

`0.2.0` reshaped the generated layout (`src/` package, `api/` instead of `runtimes/http`, dishka, ORM models inside each feature's `infra/`); a project generated from `0.1.x` cannot be moved to it with `copier update`.

## Tests

Generated tests are integration tests through real entry points: HTTP with the FastAPI lifespan, `.kiq()` through a real RabbitMQ, a FastStream broker on a real Redis. PostgreSQL tests clone a per-test database from a template built by `alembic upgrade head`. Infrastructure runs in Testcontainers, so Docker must be running.

For scaffold development: `just test-rendered` renders the canonical variant and runs its `just lint` and `just test`; `just check-template` does the same for every representative variant. Both the scaffold and generated projects use [`just`](https://github.com/casey/just) as their task runner.
