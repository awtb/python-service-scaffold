from dishka import AsyncContainer
from redis.asyncio import Redis


class TestRedisClient:
    async def test_container_client_talks_to_the_test_server(
        self, container: AsyncContainer, redis_client: Redis
    ) -> None:
        client = await container.get(Redis)

        await client.set("greeting", "hello")

        assert await redis_client.get("greeting") == "hello"
