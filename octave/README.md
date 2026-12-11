# ltcodes for GNU Octave

Validate Lithuanian personal codes, company codes, VAT numbers and IBANs.

```octave
pkg install https://github.com/ello-lithuania/ltcodes/raw/main/octave/dist/ltcodes-1.0.0.tar.gz
pkg load ltcodes

lt_is_personal_code ("33309240064")   # 1
lt_birth_date ("33309240064")         # 1933 9 24
lt_is_company_code ("110003978")      # 1
lt_is_vat_number ("LT119511515")      # 1
lt_is_iban ({"LT121000011101001000", "LT121000011101001001"})   # 1 0
```

A valid check digit only proves that a code is well formed, not that it was issued to anyone.

Made by Justas at [kokybiskasvetaine.lt](https://kokybiskasvetaine.lt/).
