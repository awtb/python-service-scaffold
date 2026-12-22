from typing import Protocol


class PingDispatcher(Protocol):
    async def request_ping(self, message: str) -> None: ...
