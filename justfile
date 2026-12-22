# Scaffold development tasks.

render_root         := "examples/generated"
project_description := "Minimal Python service scaffold"
python_version      := "3.15"

# Show available recipes.
help:
    @just --list

# Install the git hooks (conventional commit messages).
install:
    uvx pre-commit install --hook-type commit-msg

# Print the current scaffold version.
version:
    @cat VERSION

# Render the canonical example project (API + PostgreSQL + users).
render:
    @just _render 'users-service' 'users_service' 'Users Service' \
        include_http_runtime=true include_postgresql_integration=true include_users_feature=true

# Render the canonical example project, then lint and test it.
test-rendered:
    @just _render-check 'users-service' 'users_service' 'Users Service' \
        include_http_runtime=true include_postgresql_integration=true include_users_feature=true

# Render the canonical example and show its resolved compose config.
compose-config-rendered: render
    docker compose -f {{ render_root }}/users-service/compose.dev.yml config

# Render, lint and test the full matrix of representative variants (needs Docker).
check-template: test-rendered
    @just _render-check 'cli-service'        'cli_service'        'CLI Service' \
        include_http_runtime=false
    @just _render-check 'api-service'        'api_service'        'API Service' \
        include_http_runtime=true
    @just _render-check 'database-service'   'database_service'   'Database Service' \
        include_http_runtime=false include_postgresql_integration=true
    @just _render-check 'workers-service'    'workers_service'    'Workers Service' \
        include_http_runtime=false include_workers_runtime=true
    @just _render-check 'jobs-api-service'   'jobs_api_service'   'Jobs API Service' \
        include_http_runtime=true include_workers_runtime=true
    @just _render-check 'stream-service'     'stream_service'     'Stream Service' \
        include_http_runtime=false include_redis_integration=true include_stream_runtime=true
    @just _render-check 'bot-service'        'bot_service'        'Bot Service' \
        include_http_runtime=true include_tg_bot_runtime=true
    @just _render-check 'templating-service' 'templating_service' 'Templating Service' \
        include_http_runtime=false include_templating_component=true
    @just _render-check 'untested-service'   'untested_service'   'Untested Service' \
        include_http_runtime=true include_postgresql_integration=true include_users_feature=true \
        include_tests=false
    @just _render-check 'full-service'       'full_service'       'Full Service' \
        include_http_runtime=true include_tg_bot_runtime=true include_workers_runtime=true \
        include_redis_integration=true include_stream_runtime=true \
        include_postgresql_integration=true include_users_feature=true \
        include_templating_component=true

# Remove every rendered example project.
clean-generated:
    rm -rf {{ render_root }}/*

# Render the working tree into examples/generated/<slug>. Extra answers are bare key=value pairs.
_render slug package name *answers:
    rm -rf {{ render_root }}/{{ slug }}
    copier copy --defaults --vcs-ref HEAD \
        -d project_name='{{ name }}' \
        -d project_slug='{{ slug }}' \
        -d package_name='{{ package }}' \
        -d project_description='{{ project_description }}' \
        -d python_version='{{ python_version }}' \
        {{ prepend("-d ", answers) }} \
        . {{ render_root }}/{{ slug }}

# Render a variant, then run its own `just lint` and, when it has tests, `just test`.
_render-check slug package name *answers:
    #!/usr/bin/env sh
    set -eu
    just _render '{{ slug }}' '{{ package }}' '{{ name }}' {{ answers }}
    cd '{{ render_root }}/{{ slug }}'
    # pre-commit only sees files git knows about.
    git init -q
    git add -A
    uv sync
    just lint
    if [ -d tests ]; then
        just test
    else
        echo 'Rendered project tests are disabled; skipping.'
    fi
