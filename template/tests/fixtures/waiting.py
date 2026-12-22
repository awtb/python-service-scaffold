import asyncio
from collections.abc import Awaitable, Callable
from time import monotonic


async def wait_for_state[T](
    read: Callable[[], Awaitable[T]],
    ready: Callable[[T], bool],
    *,
    timeout: float = 10,
    interval: float = 0.05,
) -> T:
    deadline = monotonic() + timeout
    while True:
        state = await read()
        if ready(state):
            return state
        remaining = deadline - monotonic()
        if remaining <= 0:
            raise AssertionError(f"state was not ready within {timeout}s: {state!r}")
        await asyncio.sleep(min(interval, remaining))
