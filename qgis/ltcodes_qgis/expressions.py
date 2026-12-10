"""Expression functions: lt_code_kinds(), lt_code_valid(), lt_birth_date()."""
from qgis.core import QgsExpression, qgsfunction
from qgis.PyQt.QtCore import QDate

from . import ltcodes
from .common import kinds, text

GROUP = "Lithuanian codes"


@qgsfunction(group=GROUP, referenced_columns=[], register=False)
def lt_code_kinds(value, feature, parent):
    """
    Lists what a Lithuanian code is valid as: <b>personal</b>, <b>company</b>,
    <b>vat</b> and/or <b>iban</b>, separated by commas. Returns an empty string
    when the value is valid as nothing.
    <h4>Syntax</h4><p>lt_code_kinds(<i>value</i>)</p>
    <h4>Examples</h4>
    <ul><li>lt_code_kinds('33309240064') &rarr; 'personal'</li>
    <li>lt_code_kinds('123033512') &rarr; 'company,vat'</li>
    <li>lt_code_kinds('LT12 1000 0111 0100 1000') &rarr; 'iban'</li></ul>
    """
    return ",".join(kinds(value))


@qgsfunction(group=GROUP, referenced_columns=[], register=False)
def lt_code_valid(value, kind="any", feature=None, parent=None):
    """
    Returns true when the value is a valid Lithuanian code of the given kind:
    'personal' (asmens kodas), 'company' (juridinio asmens kodas), 'vat'
    (PVM moketojo kodas), 'iban' or 'any' (the default).
    <h4>Syntax</h4><p>lt_code_valid(<i>value</i>[, <i>kind</i>])</p>
    <h4>Examples</h4>
    <ul><li>lt_code_valid('33309240064') &rarr; true</li>
    <li>lt_code_valid('33309240064', 'company') &rarr; false</li>
    <li>lt_code_valid("vat_code", 'vat')</li></ul>
    """
    kind = text(kind).lower() or "any"
    if kind != "any" and kind not in ltcodes.KINDS:
        if parent is not None:
            parent.setEvalErrorString("kind must be one of: any, personal, company, vat, iban")
        return None
    return bool(kinds(value, None if kind == "any" else kind))


@qgsfunction(group=GROUP, referenced_columns=[], register=False)
def lt_birth_date(value, feature, parent):
    """
    Returns the birth date carried by a valid Lithuanian personal code, or NULL
    (also for codes that start with 9, which carry no date).
    <h4>Syntax</h4><p>lt_birth_date(<i>value</i>)</p>
    <h4>Example</h4><ul><li>lt_birth_date('33309240064') &rarr; 1933-09-24</li></ul>
    """
    code = text(value)
    if not ltcodes.is_personal_code(code):
        return None
    d = ltcodes.birth_date(code)
    return QDate(*d) if d else None


FUNCTIONS = (lt_code_kinds, lt_code_valid, lt_birth_date)


def register():
    for f in FUNCTIONS:
        if QgsExpression.isFunctionName(f.name()):
            QgsExpression.unregisterFunction(f.name())
        QgsExpression.registerFunction(f)
