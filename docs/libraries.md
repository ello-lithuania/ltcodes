# Libraries

Every version passes the same [shared test cases](https://github.com/ello-lithuania/ltcodes/blob/main/test_vectors.json).

| Language | Package |
|---|---|
| Rust | `ltcodes` on crates.io, with a command line tool |
| JavaScript and TypeScript | `@ellolt/ltcodes` on npm |
| C and ESP-IDF | `ello-lithuania/ltcodes` in the ESP Component Registry |
| R | `ltcodes` on CRAN |
| D | `ltcodes` on the DUB registry |
| Clojure | `net.clojars.ellolt/ltcodes` on Clojars |
| Haxe | `ltcodes` on lib.haxe.org |
| SWI-Prolog | `ltcodes` pack |

## JavaScript

```js
const lt = require('@ellolt/ltcodes');

lt.isPersonalCode('33309240064');      // true
lt.birthDate('33309240064');           // { year: 1933, month: 9, day: 24 }
lt.isCompanyCode('123033512');         // true
lt.isVatNumber('LT119511515');         // true
lt.isIban('LT12 1000 0111 0100 1000'); // true
```

## Rust

```rust
assert!(ltcodes::is_personal_code("33309240064"));
assert_eq!(ltcodes::birth_date("33309240064"), Some((1933, 9, 24)));
assert!(ltcodes::is_company_code("123033512"));
```

## Command line

```
cargo install ltcodes
ltcodes 123033512
```

The exit status is 0 when every code is valid and 1 when any is invalid, so the command works in scripts.
