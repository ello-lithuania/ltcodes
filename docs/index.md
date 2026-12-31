# ltcodes

`ltcodes` checks the four codes that turn up in Lithuanian forms: the personal code, the company code, the VAT number and the IBAN. It is one small set of rules, written in many programming languages, with no dependencies.

```
$ ltcodes 33309240064 123033512 "LT12 1000 0111 0100 1000" 33309240164
33309240064: valid personal code, born 1933-09-24
123033512: valid company code, VAT number
LT12 1000 0111 0100 1000: valid IBAN
33309240164: invalid
```

The codes in this guide are test values from the project.

## The four codes at a glance

| Code | Lithuanian name | Length | Check |
|---|---|---|---|
| Personal code | asmens kodas | 11 digits | birth date and check digit |
| Company code | juridinio asmens kodas | 9 digits | check digit |
| VAT number | PVM mokėtojo kodas | 9 or 12 digits, often after `LT` | a fixed 1 before the check digit, and the check digit |
| IBAN | tarptautinis banko sąskaitos numeris | 20 characters that start with `LT` | MOD-97 |

## What a check digit can tell you

A correct check digit shows that a code is well formed, so it catches typing mistakes. It does not show that the code was ever issued, or that it belongs to the person who typed it. For that you need the register itself.

## Where to go next

- [Check digits by hand](rules.md) works through each rule with real numbers.
- [Codes in web forms](forms.md) covers spaces, prefixes, error texts and privacy.
- [Libraries](libraries.md) lists the packages by language.

The project is free software under the MIT licence. It is maintained by [KokybiskaSvetaine.lt](https://kokybiskasvetaine.lt/en/), a web development studio in Lithuania. Report mistakes in the [issue tracker](https://github.com/ello-lithuania/ltcodes/issues).
