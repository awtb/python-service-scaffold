from pydantic import BaseModel, Field


class PingRequest(BaseModel):
    message: str = Field(min_length=1, max_length=255)
