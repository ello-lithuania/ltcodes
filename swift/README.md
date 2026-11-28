# LTCodes (Swift)

Validate Lithuanian personal codes (*asmens kodas*), company codes, VAT numbers and IBANs. No dependencies; the same rules and [shared test vectors](../test_vectors.json) as the other ltcodes versions.

## Install

Swift Package Manager:

```swift
.package(url: "https://github.com/ello-lithuania/ltcodes.git", from: "0.1.0")
```

CocoaPods:

```ruby
pod 'LTCodes'
```

## Use

```swift
import LTCodes

LTCodes.isPersonalCode("33309240064")       // true
LTCodes.birthDate("33309240064")            // 1933-09-24
LTCodes.isCompanyCode("110003978")          // true
LTCodes.isVatNumber("LT 100001919017")      // true
LTCodes.isIban("LT12 1000 0111 0100 1000")  // true
LTCodes.kinds("LT119511515")                // [.vat]
```

A valid check digit only proves that a code is well formed, not that it was issued to anyone.

Made by Justas, [kokybiskasvetaine.lt](https://kokybiskasvetaine.lt/). MIT licence.
