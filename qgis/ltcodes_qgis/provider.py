"""Processing provider: Lithuanian codes."""
import os

from qgis.core import QgsProcessingProvider
from qgis.PyQt.QtGui import QIcon

from .algorithm import ValidateLtCodes


class LtCodesProvider(QgsProcessingProvider):
    def id(self):
        return "ltcodes"

    def name(self):
        return "Lithuanian codes"

    def icon(self):
        return QIcon(os.path.join(os.path.dirname(__file__), "icon.png"))

    def loadAlgorithms(self):  # noqa: N802 (QGIS API name)
        self.addAlgorithm(ValidateLtCodes())
