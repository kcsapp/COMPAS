try:
    from importlib.metadata import PackageNotFoundError, version
except ImportError:  # pragma: no cover
    from importlib_metadata import PackageNotFoundError, version


__all__ = []

__copyright__ = "Copyright 2022 COMPAS developers"
__contributors__ = "https://github.com/TeamCOMPAS/COMPAS/graphs/contributors"

try:
    __version__ = version("compas-popsynth")
except PackageNotFoundError:
    try:
        __version__ = version("compas-python-utils")
    except PackageNotFoundError:
        __version__ = "0.0.0"
