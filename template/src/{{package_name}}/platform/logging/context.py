import structlog

CONTEXT_LABEL_KEYS: tuple[str, ...] = ("correlation_id", "user_id")


def snapshot_context_labels() -> dict[str, str]:
    context = structlog.contextvars.get_contextvars()
    return {
        key: str(context[key])
        for key in CONTEXT_LABEL_KEYS
        if context.get(key) is not None
    }
