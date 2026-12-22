from faker import Faker
from polyfactory.factories.sqlalchemy_factory import SQLAlchemyFactory

FAKER = Faker()


class PersistableFactory[T](SQLAlchemyFactory[T]):
    __is_base_factory__ = True
    __set_relationships__ = False
    __faker__ = FAKER
