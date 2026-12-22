"""Route template for HTTP metric and log labels.

Resolve it AFTER routing (after ``call_next`` in a ``BaseHTTPMiddleware``):
Starlette sets ``scope["route"]`` only once a route matched. Recent FastAPI
registers ``include_router`` output behind a wrapper whose inner route path no
longer carries the include prefix, so the template cannot be read off the route
object alone: find the path tail the route's own regex accepts and keep what
preceded it.
"""

from starlette.types import Scope

UNMATCHED = "unmatched"

# Scrapes and health probes are never metered or logged: they would dominate
# the traffic of a quiet service and pin the in-flight gauge at 1.
PROBE_PATHS: frozenset[str] = frozenset({"/metrics", "/health", "/version"})


def is_probe(path: str) -> bool:
    return path in PROBE_PATHS


def route_template(scope: Scope) -> str:
    route = scope.get("route")
    regex = getattr(route, "path_regex", None)
    template = getattr(route, "path_format", None)
    if regex is None or template is None:
        return UNMATCHED
    path = str(scope.get("path") or "").removeprefix(str(scope.get("root_path") or ""))
    segments = path.split("/")
    for depth in range(1, len(segments)):
        if regex.match("/" + "/".join(segments[depth:])):
            return "/".join(segments[:depth]) + str(template)
    return str(template)
