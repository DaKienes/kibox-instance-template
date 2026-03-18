# Example-Modul

Beispiel-Modul als Startpunkt fuer eigene Module.
Durch ein echtes Modul ersetzen oder loeschen.

## Architektur

```
router.py ──> service.py ──> models.py
                              schemas.py
```

## Permissions

```
example:read    — Daten einsehen
example:manage  — Daten erstellen, bearbeiten, loeschen
```

## Models

| Model       | Tabelle         | Zweck           |
|-------------|-----------------|-----------------|
| ExampleItem | example_items   | Beispiel-Entity |
