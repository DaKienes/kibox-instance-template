from toolbox.core.registry import register_permissions

PERMISSIONS = [
    ("example:read", "View example data"),
    ("example:manage", "Create, edit and delete example data"),
]

register_permissions(PERMISSIONS)
