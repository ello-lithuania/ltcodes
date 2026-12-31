# Check digits by hand

Personal codes, company codes and VAT numbers share one rule. The IBAN has its own.

## The shared rule

1. Take every digit except the last one.
2. Multiply them by the weights 1, 2, 3, 4, 5, 6, 7, 8, 9 and then 1 again, and add the results.
3. Divide the sum by 11 and keep the remainder. If it is not 10, it is the check digit.
4. If it is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 1, 2, 3. If the remainder is 10 again, the check digit is 0.

## Company code: 123033512

| Digit | 1 | 2 | 3 | 0 | 3 | 3 | 5 | 1 |
|---|---|---|---|---|---|---|---|---|
| Weight | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| Product | 1 | 4 | 9 | 0 | 15 | 18 | 35 | 8 |

The sum is 90. 90 = 8 × 11 + 2, so the check digit is 2, which is the last digit of the code.

## Personal code: 33309240064

The first digit gives the century and the sex, and the next six give the birth date as year, month and day.

| First digit | Born in |
|---|---|
| 1, 2 | 1800–1899 |
| 3, 4 | 1900–1999 |
| 5, 6 | 2000–2099 |
| 9 | no date in the code |

Here the 3 and `330924` give 24 September 1933.

This code also needs the second pass. With the first weights the sum is 109, and 109 = 9 × 11 + 10. With the second weights the sum is 169, and 169 = 15 × 11 + 4. The check digit is 4.

A program that skips the second pass rejects codes like this one, although they are correct. Keep one in your tests.

## VAT number: LT119511515

Drop the `LT`. The number has 9 or 12 digits, and the digit before the check digit is always 1. For `119511515` the sum is 104, and 104 = 9 × 11 + 5, so the check digit is 5.

## IBAN: LT12 1000 0111 0100 1000

1. Remove the spaces: `LT121000011101001000`, 20 characters.
2. Move the first four characters to the end: `1000011101001000LT12`.
3. Replace letters with numbers, A = 10 to Z = 35. L is 21 and T is 29: `1000011101001000212912`.
4. Divide by 97. The IBAN is well formed when the remainder is 1.

The number is too long for ordinary integers in many languages, so work through it digit by digit and keep only the remainder.
