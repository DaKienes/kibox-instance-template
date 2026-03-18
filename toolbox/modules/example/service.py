from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from toolbox.modules.example.models import ExampleItem
from toolbox.modules.example.schemas import ExampleCreate, ExampleUpdate


class ExampleService:
    def __init__(self, session: AsyncSession) -> None:
        self._session = session

    async def list_items(self) -> list[ExampleItem]:
        result = await self._session.execute(
            select(ExampleItem).order_by(ExampleItem.name)
        )
        return list(result.scalars().all())

    async def get_item(self, item_id: int) -> ExampleItem | None:
        result = await self._session.execute(
            select(ExampleItem).where(ExampleItem.id == item_id)
        )
        return result.scalar_one_or_none()

    async def create_item(self, data: ExampleCreate) -> ExampleItem:
        item = ExampleItem(**data.model_dump())
        self._session.add(item)
        await self._session.commit()
        await self._session.refresh(item)
        return item

    async def update_item(
        self, item_id: int, data: ExampleUpdate
    ) -> ExampleItem | None:
        item = await self.get_item(item_id)
        if not item:
            return None
        for key, value in data.model_dump(exclude_unset=True).items():
            setattr(item, key, value)
        await self._session.commit()
        await self._session.refresh(item)
        return item

    async def delete_item(self, item_id: int) -> bool:
        item = await self.get_item(item_id)
        if not item:
            return False
        await self._session.delete(item)
        await self._session.commit()
        return True
