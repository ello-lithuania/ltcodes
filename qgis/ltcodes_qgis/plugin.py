"""Registers the Processing provider and the expression functions."""
from qgis.core import QgsApplication, QgsExpression

from .provider import LtCodesProvider

FUNCTIONS = ("lt_code_kinds", "lt_code_valid", "lt_birth_date")


class LtCodesPlugin:
    def __init__(self, iface):
        self.iface = iface
        self.provider = None

    def initProcessing(self):  # noqa: N802 (QGIS API name)
        if self.provider is None:
            self.provider = LtCodesProvider()
            QgsApplication.processingRegistry().addProvider(self.provider)

    def initGui(self):  # noqa: N802 (QGIS API name)
        self.initProcessing()
        from . import expressions  # noqa: F401 - registering happens on import
        expressions.register()

    def unload(self):
        if self.provider is not None:
            QgsApplication.processingRegistry().removeProvider(self.provider)
            self.provider = None
        for name in FUNCTIONS:
            if QgsExpression.isFunctionName(name):
                QgsExpression.unregisterFunction(name)
