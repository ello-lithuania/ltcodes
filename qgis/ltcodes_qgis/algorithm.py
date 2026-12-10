"""Processing algorithm: Validate Lithuanian codes."""
import os

from qgis.core import (
    Qgis,
    QgsField,
    QgsFields,
    QgsProcessingException,
    QgsProcessingFeatureBasedAlgorithm,
    QgsProcessingParameterEnum,
    QgsProcessingParameterField,
)
from qgis.PyQt.QtCore import QDate, QMetaType
from qgis.PyQt.QtGui import QIcon

from . import ltcodes
from .common import kinds, text

KIND_OPTIONS = (
    ("any", "Any kind"),
    ("personal", "Personal code (asmens kodas)"),
    ("company", "Company code (juridinio asmens kodas)"),
    ("vat", "VAT number (PVM moketojo kodas)"),
    ("iban", "IBAN"),
)


class ValidateLtCodes(QgsProcessingFeatureBasedAlgorithm):
    FIELD = "FIELD"
    KIND = "KIND"

    def name(self):
        return "validatecodes"

    def displayName(self):  # noqa: N802 (QGIS API name)
        return "Validate Lithuanian codes"

    def outputName(self):  # noqa: N802
        return "Validated"

    def tags(self):
        return ["lithuania", "asmens kodas", "juridinio asmens kodas", "pvm", "vat", "iban",
                "validation", "check digit", "data quality"]

    def icon(self):
        return QIcon(os.path.join(os.path.dirname(__file__), "icon.png"))

    def shortHelpString(self):  # noqa: N802
        return (
            "Checks the codes in one field and adds three fields to a copy of the layer:\n"
            "- ltc_valid: true when the value is valid (as the chosen kind, or as any kind)\n"
            "- ltc_kinds: what the value is valid as - personal, company, vat, iban\n"
            "- ltc_birth: the birth date carried by a valid personal code\n\n"
            "Personal codes (asmens kodas) are checked for the date and the check digit, "
            "company codes (juridinio asmens kodas) for the check digit, VAT numbers "
            "(PVM moketojo kodas) with or without the LT prefix, and IBANs with the MOD-97 rule. "
            "Spaces and dashes are ignored; numbers in integer fields are handled.\n\n"
            "A valid check digit only proves that a code is well formed, not that it was issued."
        )

    def createInstance(self):  # noqa: N802
        return ValidateLtCodes()

    def inputLayerTypes(self):  # noqa: N802
        return [Qgis.ProcessingSourceType.Vector]

    def supportInPlaceEdit(self, layer):  # noqa: N802
        return False

    def initParameters(self, config=None):  # noqa: N802
        self.addParameter(QgsProcessingParameterField(
            self.FIELD, "Field with codes", parentLayerParameterName="INPUT"))
        self.addParameter(QgsProcessingParameterEnum(
            self.KIND, "Valid as", options=[label for _, label in KIND_OPTIONS], defaultValue=0))

    def prepareAlgorithm(self, parameters, context, feedback):  # noqa: N802
        source = self.parameterAsSource(parameters, "INPUT", context)
        field = self.parameterAsString(parameters, self.FIELD, context)
        self.index = source.fields().lookupField(field)
        if self.index < 0:
            raise QgsProcessingException(f"Field not found: {field}")
        kind = KIND_OPTIONS[self.parameterAsEnum(parameters, self.KIND, context)][0]
        self.only = None if kind == "any" else kind
        return True

    def outputFields(self, input_fields):  # noqa: N802
        fields = QgsFields(input_fields)
        fields.append(QgsField("ltc_valid", QMetaType.Type.Bool))
        fields.append(QgsField("ltc_kinds", QMetaType.Type.QString, len=40))
        fields.append(QgsField("ltc_birth", QMetaType.Type.QDate))
        return fields

    def processFeature(self, feature, context, feedback):  # noqa: N802
        value = feature.attribute(self.index)
        found = kinds(value, self.only)
        birth = None
        if ltcodes.PERSONAL in found:
            d = ltcodes.birth_date(text(value))
            birth = QDate(*d) if d else None
        feature.setAttributes(feature.attributes() + [bool(found), ",".join(found) or None, birth])
        return [feature]
