# ltcodes

A small offline command line tool that checks Lithuanian identifiers: personal codes, company codes, VAT numbers and IBANs.

```
$ ltcodes 33309240064 123033512 "LT12 1000 0111 0100 1000" 33309240164
33309240064: valid personal code, born 1933-09-24
123033512: valid company code, VAT number
LT12 1000 0111 0100 1000: valid IBAN
33309240164: invalid
```

A valid result means that the length, the date and the check digit are right. It does not tell whether the code has been issued to anybody.

The exit status is 0 when every code is valid, 1 when any is invalid and 2 on a usage error.

## Run

```
wasmer run ello-lithuania/ltcodes -- 33309240064 123033512
```

The package is one WebAssembly module built from Rust. It needs no network and reads no files.

Source: https://github.com/ello-lithuania/ltcodes

Rules explained step by step: https://ltcodes.readthedocs.io/en/latest/rules/

Made by [kokybiskasvetaine.lt](https://kokybiskasvetaine.lt/en/), a Lithuanian developer who builds websites, online shops and custom systems.
