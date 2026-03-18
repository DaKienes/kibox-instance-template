"""Example module manifest — replace with your module."""

MODULE_ID = "example"
MODULE_LABEL = "Example"
IS_CORE = False


async def on_startup() -> None:
    """Called when the app starts. Register scheduled jobs, etc."""


async def on_shutdown() -> None:
    """Called when the app stops. Cleanup resources, etc."""
