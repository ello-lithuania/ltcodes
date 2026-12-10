"""Headless check of the plugin in real QGIS (Processing algorithm + expression functions).

docker run --rm -v "$PWD/qgis:/plugins" -e QT_QPA_PLATFORM=offscreen qgis/qgis:ltr python3 /plugins/test_qgis.py
"""
import os
import sys

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
from qgis.core import (  # noqa: E402
    Qgis, QgsApplication, QgsExpression, QgsExpressionContext, QgsExpressionContextUtils,
    QgsFeature, QgsVectorLayer,
)

app = QgsApplication([], False)
app.initQgis()
sys.path.append("/usr/share/qgis/python/plugins")
import processing  # noqa: E402
from processing.core.Processing import Processing  # noqa: E402

Processing.initialize()
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ltcodes_qgis  # noqa: E402

print("QGIS", Qgis.version())
plugin = ltcodes_qgis.classFactory(None)
plugin.initGui()

layer = QgsVectorLayer("None?field=code:string&field=num:integer", "t", "memory")
rows = [("33309240064", 123033512), ("LT12 1000 0111 0100 1000", None), ("33309240164", 110003979),
        (None, 121215434), ("90000000009", 112021238)]
for code, num in rows:
    f = QgsFeature(layer.fields())
    f.setAttributes([code, num])
    layer.dataProvider().addFeature(f)

fails = 0


def check(label, got, want):
    global fails
    ok = got == want
    fails += not ok
    print(("OK  " if ok else "BAD ") + label, got, "" if ok else f"(want {want})")


out = processing.run("ltcodes:validatecodes", {"INPUT": layer, "FIELD": "code", "KIND": 0, "OUTPUT": "memory:"})["OUTPUT"]
names = out.fields().names()
check("fields", names, ["code", "num", "ltc_valid", "ltc_kinds", "ltc_birth"])
res = [(f["ltc_valid"], f["ltc_kinds"], f["ltc_birth"].toString("yyyy-MM-dd") if f["ltc_birth"] else None)
       for f in out.getFeatures()]
check("any kind", res, [(True, "personal", "1933-09-24"), (True, "iban", None), (False, None, None),
                         (False, None, None), (True, "personal", None)])

out = processing.run("ltcodes:validatecodes", {"INPUT": layer, "FIELD": "num", "KIND": 2, "OUTPUT": "memory:"})["OUTPUT"]
check("company in integer field", [(f["ltc_valid"], f["ltc_kinds"]) for f in out.getFeatures()],
      [(True, "company"), (False, None), (False, None), (True, "company"), (True, "company")])

ctx = QgsExpressionContext()
for expr, want in [("lt_code_kinds('123033512')", "company,vat"), ("lt_code_valid('33309240064')", True),
                   ("lt_code_valid('33309240064', 'company')", False), ("lt_code_valid('LT119511515', 'vat')", True),
                   ("to_string(lt_birth_date('33309240064'))", "1933-09-24"), ("lt_birth_date('90000000009')", None),
                   ("lt_code_valid(NULL)", None)]:
    e = QgsExpression(expr)
    v = e.evaluate(ctx)
    check(expr, None if v is None or str(v) == "NULL" else v, want)
e = QgsExpression("lt_code_valid('x', 'bad')")
e.evaluate(ctx)
check("bad kind gives an error", bool(e.evalErrorString()), True)

ctx = QgsExpressionContext()
ctx.appendScopes(QgsExpressionContextUtils.globalProjectLayerScopes(layer))
e = QgsExpression('lt_code_kinds("num")')
got = []
for f in layer.getFeatures():
    ctx.setFeature(f)
    v = e.evaluate(ctx)
    got.append(None if v is None or str(v) == "NULL" else v)
check("field reference", got, ["company,vat", None, "", "company", "company"])

plugin.unload()
check("unload removes functions", QgsExpression.isFunctionName("lt_code_kinds"), False)
check("unload removes provider", QgsApplication.processingRegistry().providerById("ltcodes") is None, True)
print("FAILS", fails)
app.exitQgis()
sys.exit(1 if fails else 0)
