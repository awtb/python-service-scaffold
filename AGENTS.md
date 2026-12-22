# AGENTS.md

## Project

`python-service-scaffold` is a scaffold for Python services.

It is not a framework and not a platform layer.

Its purpose is to provide:

- a small set of composable runtimes
- a predictable project structure
- a few explicit structuring rules
- minimal boilerplate for starting a new service

## Mental model

Think in terms of **building blocks**, not a single fixed application template.

A generated project is assembled from:

- **runtimes** — ways to run the service (`cli`, `api` on FastAPI, `workers` on TaskIQ, `stream` on FastStream, `bot` on aiogram)
- **integrations** — external infrastructure (`postgres`, `redis`, etc.)
- **features** — ready-made domain packages that show the conventions end to end (`users`, `auth`)
- **structure rules** — conventions for where code should live, written into the generated `AGENTS.md` and enforced by its lint tooling

## Non-goals

This project does **not** aim to:

- enforce one universal architecture for every service
- hide Python/FastAPI/FastStream behind heavy abstractions
- generate large amounts of boilerplate
- behave like a plugin framework at runtime

## Core principles

1. Keep the baseline small.
2. Add only blocks that are explicitly selected.
3. Prefer composition over inheritance and magic.
4. Keep runtime-specific code isolated.
5. Keep the generated project understandable without scaffold internals.

## Structuring rules

- Shared bootstrap and common wiring should stay separated from business code.
- Runtime-specific entrypoints should stay inside their own runtime modules.
- Business logic should not depend directly on a specific runtime when avoidable.
- Integrations should be optional and explicit.
- Generated code should be easy to delete, replace, or simplify.

## Expected outcome

The scaffold should help create a service that is:

- small at start
- predictable in layout
- easy to extend
- easy to strip down
- not locked into one runtime
## Working on the template

- `copier.yml` holds the questions, the computed `has_*` flags and the `_exclude` list that drops a block's files. Templates read the `has_*` flags; they never repeat a "block and the block it requires" condition.
- A block's code ships with the block. Shared code with no consumer in a variant does not ship in that variant.
- Every rendered variant must pass its own `just lint` and `just test`, coverage gate included. Run `just check-template` (needs Docker) before calling a template change done.
- Rendered Python must already be `ruff format`-clean. Lines that contain the package name change length with it: write long imports and calls expanded with a trailing comma so the formatter keeps them.
- `platform/` never imports a feature, with one written exception: the model registry `platform/db/models.py`, ignored by name in the `layers` contract. A feature's ORM models and implementations live in its own `infra/` package; use cases import neither.
- Generated conventions come from one place: change `template/AGENTS.md.jinja` and the code that follows it together.
