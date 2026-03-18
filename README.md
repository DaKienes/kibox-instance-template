# KiBox Instance Template

Starter-Template fuer neue KiBox-Instanzen. Nutzt [kibox-core](https://github.com/DaKienes/kibox-core) als Git Submodule fuer die gemeinsame Infrastruktur.

## Was ist enthalten

**Aus kibox-core (Submodule):**
- Auth (JWT, LDAP, Rollen, Permissions, Rate-Limiting)
- Admin (User, Rollen, Logs, File-Browser, Storage)
- Tracker (Ticket-System)
- DB-Infrastruktur (Async SQLAlchemy, Alembic, Redis, APScheduler)
- Module-Loader (dynamisch via `KB_MODULES`)
- Frontend-Framework (React 19, TypeScript, Tailwind, i18n, Docs-System)

**Aus diesem Template:**
- Beispiel-Modul (`example`) mit vollstaendigem CRUD
- `instanceModules.ts` — Frontend-Registrierung
- Dockerfile, docker-compose, CI
- `scripts/create-module.sh` — Generator fuer neue Module

## Quick Start

```bash
# 1. Repo erstellen (von Template oder manuell)
git clone --recursive https://github.com/DaKienes/kibox-instance-template.git mein-projekt
cd mein-projekt

# 2. Konfiguration
cp .env.docker.example .env.docker
# .env.docker anpassen (DB, Redis, Secrets)

# 3. Starten
docker compose up --build -d

# 4. Oeffnen
# https://localhost (Default: admin@kibox.local / admin)
```

## Neues Modul erstellen

```bash
./scripts/create-module.sh crm
```

Das erstellt:
- `toolbox/modules/crm/` — Backend (module.py, router.py, service.py, models.py, schemas.py, permissions.py)
- `frontend/src/modules/crm/` — Frontend Page

Dann manuell:
1. **`frontend/src/instanceModules.ts`** — `registerModule()` Aufruf hinzufuegen
2. **`docker-compose.yml`** — Volume-Mount hinzufuegen
3. **`.env.docker`** — `KB_MODULES=example,crm`
4. **Alembic Migration** — `alembic revision --autogenerate -m "add crm"`
5. **Rebuild** — `docker compose up --build -d`

## Projektstruktur

```
mein-projekt/
├── core/                          # Git Submodule (kibox-core)
├── toolbox/modules/               # Deine Module
│   └── example/
│       ├── module.py              # Manifest (MODULE_ID, on_startup)
│       ├── router.py              # FastAPI-Router
│       ├── service.py             # Geschaeftslogik
│       ├── models.py              # SQLAlchemy-Modelle
│       ├── schemas.py             # Pydantic Schemas
│       ├── permissions.py         # Permission-Definitionen
│       └── CLAUDE.md              # Modul-Dokumentation
├── frontend/src/
│   ├── instanceModules.ts         # Modul-Registrierung
│   └── modules/example/           # React Pages
├── scripts/create-module.sh       # Modul-Generator
├── Dockerfile
├── docker-compose.yml
└── .env.docker
```

## Core-Update

```bash
cd core && git pull origin master && cd ..
git add core
git commit -m "chore: core update"
docker compose up --build -d
```

## Module ein/ausschalten

In `.env.docker`:
```bash
# Bestimmte Module:
KB_MODULES=crm,example

# Alle Module:
KB_MODULES=all

# Nur Core (Admin + Tracker):
KB_MODULES=
```

Backend UND Frontend passen sich automatisch an.

## CI einrichten

1. GitHub Repo erstellen
2. Secret `CORE_TOKEN` setzen (Personal Access Token mit `repo` Scope)
3. Push — CI laeuft automatisch (Lint + TypeCheck + Build)

## Konventionen

Siehe `core/CLAUDE.md` fuer:
- Code-Style (Python: async, Pydantic, 88 Zeichen | TS: strict, i18n)
- API-Design (`/api/{module}/{resource}`, REST)
- Berechtigungssystem (Permission als Dependency)
- Naming (snake_case Python, camelCase TS, PascalCase Components)
