# Lithuanian Codes Validator (QGIS plugin)

Validates Lithuanian personal codes (asmens kodas), company codes (juridinio asmens kodas),
VAT numbers (PVM mokėtojo kodas) and IBANs in QGIS attribute tables.

- **Processing → Lithuanian codes → Validate Lithuanian codes**: pick a layer and the field
  with codes; the output gets `ltc_valid`, `ltc_kinds` and `ltc_birth`.
- **Expression functions** (group *Lithuanian codes*): `lt_code_kinds(value)`,
  `lt_code_valid(value[, kind])`, `lt_birth_date(value)` – for the field calculator,
  filters, labels and rule-based styling.

The rules come from [ltcodes](https://github.com/ello-lithuania/ltcodes) and pass its
shared `test_vectors.json`. QGIS 3.40 or newer, including QGIS 4 (Qt6). MIT licence.
Made by [Kokybiška svetainė](https://kokybiskasvetaine.lt/).
