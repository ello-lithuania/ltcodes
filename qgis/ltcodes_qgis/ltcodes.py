"""Validate Lithuanian personal codes, company codes, VAT numbers and IBANs.

Pure Python port of the ltcodes library (https://github.com/ello-lithuania/ltcodes);
the shared cases in test_vectors.json pass. A valid check digit only proves that a
code is well formed, not that it was issued to anyone.
"""

PERSONAL = "personal"
COMPANY = "company"
VAT = "vat"
IBAN = "iban"
KINDS = (PERSONAL, COMPANY, VAT, IBAN)


def _digits(s):
    if not s or any(c < "0" or c > "9" for c in s):
        return None
    return [ord(c) - 48 for c in s]


def _check_digit(d):
    """Weights 1 to 9, then 3 to 9, 1, 2 if the first pass gives 10."""
    def pass_(shift):
        return sum((1 + (i + shift) % 9) * n for i, n in enumerate(d)) % 11
    first = pass_(0)
    return first if first != 10 else pass_(2) % 10


def _days_in_month(year, month):
    if month in (1, 3, 5, 7, 8, 10, 12):
        return 31
    if month in (4, 6, 9, 11):
        return 30
    if month == 2:
        return 29 if (year % 4 == 0 and year % 100 != 0) or year % 400 == 0 else 28
    return 0


def birth_date(code):
    """(year, month, day) from a personal code, or None (no valid date, or it starts with 9)."""
    d = _digits(code)
    if d is None or len(d) != 11:
        return None
    century = {1: 1800, 2: 1800, 3: 1900, 4: 1900, 5: 2000, 6: 2000}.get(d[0])
    if century is None:
        return None
    y, m, day = century + d[1] * 10 + d[2], d[3] * 10 + d[4], d[5] * 10 + d[6]
    if day < 1 or day > _days_in_month(y, m):
        return None
    return (y, m, day)


def is_personal_code(code):
    """Personal code (asmens kodas): 11 digits, date and check digit."""
    d = _digits(code)
    if d is None or len(d) != 11 or (d[0] != 9 and birth_date(code) is None):
        return False
    return _check_digit(d[:10]) == d[10]


def is_company_code(code):
    """Company code (juridinio asmens kodas): 9 digits with a check digit."""
    d = _digits(code)
    return d is not None and len(d) == 9 and _check_digit(d[:8]) == d[8]


def _compact(s):
    return "".join(c for c in s if not c.isspace() and c != "-").upper()


def is_vat_number(code):
    """VAT number (PVM moketojo kodas), with or without the LT prefix."""
    c = _compact(code)
    if c.startswith("LT"):
        c = c[2:]
    d = _digits(c)
    if d is None or len(d) not in (9, 12):
        return False
    marker = 7 if len(d) == 9 else 10
    return d[marker] == 1 and _check_digit(d[:-1]) == d[-1]


def is_iban(code):
    """Lithuanian IBAN: 20 characters, the LT prefix and the MOD-97 rule."""
    c = _compact(code)
    if len(c) != 20 or not c.startswith("LT"):
        return False
    rem = 0
    for ch in c[4:] + c[:4]:
        if "0" <= ch <= "9":
            rem = (rem * 10 + ord(ch) - 48) % 97
        elif "A" <= ch <= "Z":
            rem = (rem * 100 + ord(ch) - 55) % 97
        else:
            return False
    return rem == 1


CHECKS = {PERSONAL: is_personal_code, COMPANY: is_company_code, VAT: is_vat_number, IBAN: is_iban}


def kinds(code):
    """All kinds the code is valid as, in the order personal, company, vat, iban."""
    code = "" if code is None else str(code).strip()
    return [k for k in KINDS if CHECKS[k](code)]
