from dataclasses import dataclass
from uuid import UUID


@dataclass(frozen=True, slots=True)
class AccessTokenDTO:
    access_token: str
    expires_in: int


@dataclass(frozen=True, slots=True)
class SessionClaimsDTO:
    user_id: UUID
