import enum
from dataclasses import dataclass, fields


class Unset(enum.Enum):
    UNSET = "unset"


UNSET = Unset.UNSET


@dataclass(frozen=True)
class PartialUpdateDTO:
    def changes(self) -> dict[str, object]:
        return {
            field.name: value
            for field in fields(self)
            if (value := getattr(self, field.name)) is not UNSET
        }


@dataclass(frozen=True, slots=True)
class PageDTO[T]:
    items: list[T]
    page: int
    page_size: int
    total_pages: int
    total_items: int
