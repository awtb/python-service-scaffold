from collections.abc import Mapping
from typing import Protocol


class TemplateRenderer(Protocol):
    async def render(
        self, template_name: str, context: Mapping[str, object] | None = None
    ) -> str: ...
