from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

import toolbox.modules.example.permissions  # noqa: F401
from toolbox.core.auth.dependencies import require_permission
from toolbox.core.auth.models import User
from toolbox.core.db import get_session
from toolbox.modules.example.schemas import (
    ExampleCreate,
    ExampleResponse,
    ExampleUpdate,
)
from toolbox.modules.example.service import ExampleService

router = APIRouter(prefix="/api/example", tags=["example"])


@router.get("", response_model=list[ExampleResponse])
async def list_items(
    _: User = Depends(require_permission("example:read")),
    session: AsyncSession = Depends(get_session),
) -> list[ExampleResponse]:
    svc = ExampleService(session)
    items = await svc.list_items()
    return [ExampleResponse.model_validate(i) for i in items]


@router.get("/{item_id}", response_model=ExampleResponse)
async def get_item(
    item_id: int,
    _: User = Depends(require_permission("example:read")),
    session: AsyncSession = Depends(get_session),
) -> ExampleResponse:
    svc = ExampleService(session)
    item = await svc.get_item(item_id)
    if not item:
        raise HTTPException(404, "Item not found")
    return ExampleResponse.model_validate(item)


@router.post("", response_model=ExampleResponse, status_code=201)
async def create_item(
    data: ExampleCreate,
    _: User = Depends(require_permission("example:manage")),
    session: AsyncSession = Depends(get_session),
) -> ExampleResponse:
    svc = ExampleService(session)
    item = await svc.create_item(data)
    return ExampleResponse.model_validate(item)


@router.put("/{item_id}", response_model=ExampleResponse)
async def update_item(
    item_id: int,
    data: ExampleUpdate,
    _: User = Depends(require_permission("example:manage")),
    session: AsyncSession = Depends(get_session),
) -> ExampleResponse:
    svc = ExampleService(session)
    item = await svc.update_item(item_id, data)
    if not item:
        raise HTTPException(404, "Item not found")
    return ExampleResponse.model_validate(item)


@router.delete("/{item_id}", status_code=204)
async def delete_item(
    item_id: int,
    _: User = Depends(require_permission("example:manage")),
    session: AsyncSession = Depends(get_session),
) -> None:
    svc = ExampleService(session)
    if not await svc.delete_item(item_id):
        raise HTTPException(404, "Item not found")
