# Codes in web forms

Notes for checkout, invoice and registration forms that ask for Lithuanian codes.

## Accept what people type

- Let people type spaces and hyphens in an IBAN or a VAT number, and remove them before the check. IBANs are usually copied in groups of four.
- Accept a VAT number with and without `LT`, in upper or lower case, and store one form of it.
- Store codes as text. A number field may format a long code or lose digits.

## One field or two

A company code and a VAT number are different numbers, and a 9-digit value can pass both checks. `123033512` does. If an invoice needs both, use two fields with clear labels. If the form has one field, `kinds()` returns everything the value is valid as:

```js
const lt = require('@ellolt/ltcodes');

lt.kinds('123033512'); // ['company', 'vat']
```

Many companies are not registered for VAT, so do not make the VAT number required.

## Say what is wrong

"Invalid value" does not help. A message can name the likely cause:

- The length is wrong: "A company code has 9 digits. You typed 8."
- The check digit is wrong: "Please check the digits, one of them looks mistyped."

Check in the browser for a quick answer, and check again on the server, because the browser check can be skipped.

## Personal codes need care

A personal code identifies one person and shows the birth date and sex. Ask for it only when the law or the service needs it. Keep it out of web addresses, log files and error reports, and use made-up test values in development.

## What the check does not cover

The check does not look up a register. A well formed VAT number may be unregistered or closed. The European Commission runs the VIES service for checking VAT numbers of EU businesses.
