#!/usr/bin/env bash
# Usage: ./scripts/create-module.sh <module_name>
# Creates a new KiBox module with all required files.

set -euo pipefail

if [ -z "${1:-}" ]; then
  echo "Usage: $0 <module_name>"
  echo "Example: $0 crm"
  exit 1
fi

MODULE="$1"
MODULE_UPPER="$(echo "$MODULE" | sed 's/.*/\u&/')"  # Capitalize first letter
BACKEND="toolbox/modules/$MODULE"
FRONTEND="frontend/src/modules/$MODULE"

if [ -d "$BACKEND" ]; then
  echo "Error: $BACKEND already exists"
  exit 1
fi

echo "Creating module: $MODULE"

# ── Backend ──────────────────────────────────────────────────

mkdir -p "$BACKEND"

cat > "$BACKEND/__init__.py" << 'EOF'
EOF

cat > "$BACKEND/module.py" << PYEOF
"""${MODULE_UPPER} module manifest."""

MODULE_ID = "${MODULE}"
MODULE_LABEL = "${MODULE_UPPER}"
IS_CORE = False


async def on_startup() -> None:
    """Called when the app starts."""


async def on_shutdown() -> None:
    """Called when the app stops."""
PYEOF

cat > "$BACKEND/permissions.py" << PYEOF
from toolbox.core.registry import register_permissions

PERMISSIONS = [
    ("${MODULE}:read", "View ${MODULE} data"),
    ("${MODULE}:manage", "Create, edit and delete ${MODULE} data"),
]

register_permissions(PERMISSIONS)
PYEOF

cat > "$BACKEND/models.py" << PYEOF
from datetime import datetime

from sqlalchemy import DateTime, Integer, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from toolbox.core.db import Base


class ${MODULE_UPPER}Item(Base):
    __tablename__ = "${MODULE}_items"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    name: Mapped[str] = mapped_column(String(255), unique=True, nullable=False)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
PYEOF

cat > "$BACKEND/schemas.py" << PYEOF
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class ${MODULE_UPPER}Create(BaseModel):
    name: str = Field(..., min_length=1, max_length=255)
    description: str | None = None


class ${MODULE_UPPER}Update(BaseModel):
    name: str | None = Field(None, min_length=1, max_length=255)
    description: str | None = None


class ${MODULE_UPPER}Response(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    description: str | None
    created_at: datetime
PYEOF

cat > "$BACKEND/service.py" << PYEOF
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from toolbox.modules.${MODULE}.models import ${MODULE_UPPER}Item
from toolbox.modules.${MODULE}.schemas import ${MODULE_UPPER}Create, ${MODULE_UPPER}Update


class ${MODULE_UPPER}Service:
    def __init__(self, session: AsyncSession) -> None:
        self._session = session

    async def list_items(self) -> list[${MODULE_UPPER}Item]:
        result = await self._session.execute(
            select(${MODULE_UPPER}Item).order_by(${MODULE_UPPER}Item.name)
        )
        return list(result.scalars().all())

    async def get_item(self, item_id: int) -> ${MODULE_UPPER}Item | None:
        result = await self._session.execute(
            select(${MODULE_UPPER}Item).where(${MODULE_UPPER}Item.id == item_id)
        )
        return result.scalar_one_or_none()

    async def create_item(self, data: ${MODULE_UPPER}Create) -> ${MODULE_UPPER}Item:
        item = ${MODULE_UPPER}Item(**data.model_dump())
        self._session.add(item)
        await self._session.commit()
        await self._session.refresh(item)
        return item

    async def update_item(self, item_id: int, data: ${MODULE_UPPER}Update) -> ${MODULE_UPPER}Item | None:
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
PYEOF

cat > "$BACKEND/router.py" << PYEOF
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

import toolbox.modules.${MODULE}.permissions  # noqa: F401
from toolbox.core.auth.dependencies import require_permission
from toolbox.core.auth.models import User
from toolbox.core.db import get_session
from toolbox.modules.${MODULE}.schemas import ${MODULE_UPPER}Create, ${MODULE_UPPER}Response, ${MODULE_UPPER}Update
from toolbox.modules.${MODULE}.service import ${MODULE_UPPER}Service

router = APIRouter(prefix="/api/${MODULE}", tags=["${MODULE}"])


@router.get("", response_model=list[${MODULE_UPPER}Response])
async def list_items(
    _: User = Depends(require_permission("${MODULE}:read")),
    session: AsyncSession = Depends(get_session),
) -> list[${MODULE_UPPER}Response]:
    svc = ${MODULE_UPPER}Service(session)
    return [${MODULE_UPPER}Response.model_validate(i) for i in await svc.list_items()]


@router.get("/{item_id}", response_model=${MODULE_UPPER}Response)
async def get_item(
    item_id: int,
    _: User = Depends(require_permission("${MODULE}:read")),
    session: AsyncSession = Depends(get_session),
) -> ${MODULE_UPPER}Response:
    svc = ${MODULE_UPPER}Service(session)
    item = await svc.get_item(item_id)
    if not item:
        raise HTTPException(404, "Item not found")
    return ${MODULE_UPPER}Response.model_validate(item)


@router.post("", response_model=${MODULE_UPPER}Response, status_code=201)
async def create_item(
    data: ${MODULE_UPPER}Create,
    _: User = Depends(require_permission("${MODULE}:manage")),
    session: AsyncSession = Depends(get_session),
) -> ${MODULE_UPPER}Response:
    svc = ${MODULE_UPPER}Service(session)
    return ${MODULE_UPPER}Response.model_validate(await svc.create_item(data))


@router.put("/{item_id}", response_model=${MODULE_UPPER}Response)
async def update_item(
    item_id: int,
    data: ${MODULE_UPPER}Update,
    _: User = Depends(require_permission("${MODULE}:manage")),
    session: AsyncSession = Depends(get_session),
) -> ${MODULE_UPPER}Response:
    svc = ${MODULE_UPPER}Service(session)
    item = await svc.update_item(item_id, data)
    if not item:
        raise HTTPException(404, "Item not found")
    return ${MODULE_UPPER}Response.model_validate(item)


@router.delete("/{item_id}", status_code=204)
async def delete_item(
    item_id: int,
    _: User = Depends(require_permission("${MODULE}:manage")),
    session: AsyncSession = Depends(get_session),
) -> None:
    svc = ${MODULE_UPPER}Service(session)
    if not await svc.delete_item(item_id):
        raise HTTPException(404, "Item not found")
PYEOF

cat > "$BACKEND/CLAUDE.md" << MDEOF
# ${MODULE_UPPER}-Modul

TODO: Beschreibung des Moduls.

## Architektur

\`\`\`
router.py ──> service.py ──> models.py
                              schemas.py
\`\`\`

## Permissions

\`\`\`
${MODULE}:read    — Daten einsehen
${MODULE}:manage  — Daten erstellen, bearbeiten, loeschen
\`\`\`

## Models

| Model           | Tabelle         | Zweck           |
|-----------------|-----------------|-----------------|
| ${MODULE_UPPER}Item | ${MODULE}_items | TODO            |
MDEOF

# ── Frontend ─────────────────────────────────────────────────

mkdir -p "$FRONTEND"

cat > "$FRONTEND/${MODULE_UPPER}Page.tsx" << TSXEOF
import { useEffect, useState } from "react";
import client from "../../core/api/client";

interface ${MODULE_UPPER}Item {
  id: number;
  name: string;
  description: string | null;
  created_at: string;
}

export default function ${MODULE_UPPER}Page() {
  const [items, setItems] = useState<${MODULE_UPPER}Item[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    client
      .get<${MODULE_UPPER}Item[]>("/${MODULE}")
      .then((r) => setItems(r.data))
      .catch(() => {})
      .finally(() => setLoading(false));
  }, []);

  return (
    <div className="p-6">
      <h1 className="text-xl font-bold text-text-primary mb-4">${MODULE_UPPER}</h1>
      {loading ? (
        <p className="text-text-muted">Loading...</p>
      ) : items.length === 0 ? (
        <p className="text-text-muted">No items yet.</p>
      ) : (
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b border-border text-left text-text-muted">
              <th className="py-2 px-3">ID</th>
              <th className="py-2 px-3">Name</th>
              <th className="py-2 px-3">Description</th>
            </tr>
          </thead>
          <tbody>
            {items.map((item) => (
              <tr key={item.id} className="border-b border-border">
                <td className="py-2 px-3 text-text-secondary">{item.id}</td>
                <td className="py-2 px-3 text-text-primary">{item.name}</td>
                <td className="py-2 px-3 text-text-secondary">{item.description ?? "—"}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
}
TSXEOF

echo ""
echo "=== Module '$MODULE' created ==="
echo ""
echo "Backend:  $BACKEND/"
echo "Frontend: $FRONTEND/"
echo ""
echo "Next steps:"
echo "  1. Add to frontend/src/instanceModules.ts:"
echo "     registerModule({ id: '$MODULE', ... })"
echo "  2. Add to docker-compose.yml volumes:"
echo "     - ./toolbox/modules/$MODULE:/app/toolbox/modules/$MODULE"
echo "  3. Add to .env.docker KB_MODULES:"
echo "     KB_MODULES=...,${MODULE}"
echo "  4. Create Alembic migration:"
echo "     alembic revision --autogenerate -m 'add ${MODULE} module'"
echo "  5. Rebuild: docker compose up --build -d"
