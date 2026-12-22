from pydantic import BaseModel


class Page[T: BaseModel](BaseModel):
    items: list[T]
    page: int
    page_size: int
    total_pages: int
    total_items: int
