"""Helpers shared by the algorithm and the expression functions."""
from qgis.core import NULL

from . import ltcodes


def text(value):
    """Field value as code text: NULL -> '', 123.0 -> '123'."""
    if value is None or value == NULL:
        return ""
    if isinstance(value, float) and value.is_integer():
        value = int(value)
    return str(value).strip()


def kinds(value, only=None):
    """Kinds the value is valid as; with `only`, just that kind (or nothing)."""
    found = ltcodes.kinds(text(value))
    return [k for k in found if k == only] if only else found
