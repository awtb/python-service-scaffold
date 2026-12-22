import pytest
from faker import Faker

from tests.factories.infra import FAKER


@pytest.fixture
def faker() -> Faker:
    return FAKER
