// LTCodes – validate Lithuanian personal codes, company codes, VAT numbers and IBANs.
//
// A valid check digit only proves that a code is well formed, not that it was
// issued to anyone. Same rules and shared test vectors as the other ltcodes
// versions: https://github.com/ello-lithuania/ltcodes

/// Validators for Lithuanian codes. All functions are pure and thread-safe.
public enum LTCodes {

    /// A birth date read from a personal code.
    public struct BirthDate: Equatable, Hashable, CustomStringConvertible {
        public let year: Int
        public let month: Int
        public let day: Int

        public init(year: Int, month: Int, day: Int) {
            self.year = year
            self.month = month
            self.day = day
        }

        public var description: String {
            let pad = { (n: Int) in n < 10 ? "0\(n)" : "\(n)" }
            return "\(year)-\(pad(month))-\(pad(day))"
        }
    }

    /// What a code can be valid as.
    public enum Kind: String, CaseIterable {
        case personal, company, vat, iban
    }

    /// Returns the birth date in a personal code, or `nil` when the code has no
    /// valid date (codes that start with 9 carry none).
    public static func birthDate(_ code: String) -> BirthDate? {
        guard let d = digits(code), d.count == 11, let base = century[d[0]] else { return nil }
        let year = base + d[1] * 10 + d[2]
        let month = d[3] * 10 + d[4]
        let day = d[5] * 10 + d[6]
        guard day >= 1, day <= daysInMonth(year, month) else { return nil }
        return BirthDate(year: year, month: month, day: day)
    }

    /// Tests a personal code (asmens kodas).
    public static func isPersonalCode(_ code: String) -> Bool {
        guard let d = digits(code), d.count == 11 else { return false }
        if d[0] != 9 && birthDate(code) == nil { return false }
        return checkDigit(Array(d[0..<10])) == d[10]
    }

    /// Tests a company code (juridinio asmens kodas).
    public static func isCompanyCode(_ code: String) -> Bool {
        guard let d = digits(code), d.count == 9 else { return false }
        return checkDigit(Array(d[0..<8])) == d[8]
    }

    /// Tests a VAT number (PVM mokėtojo kodas), with or without the LT prefix.
    /// Spaces and hyphens are ignored.
    public static func isVatNumber(_ code: String) -> Bool {
        var c = compact(code)
        if c.hasPrefix("LT") { c.removeFirst(2) }
        guard let d = digits(c), d.count == 9 || d.count == 12 else { return false }
        let marker = d.count == 9 ? 7 : 10
        return d[marker] == 1 && checkDigit(Array(d.dropLast())) == d[d.count - 1]
    }

    /// Tests a Lithuanian IBAN: 20 characters, the LT prefix and the MOD-97 rule.
    /// Spaces and hyphens are ignored.
    public static func isIban(_ code: String) -> Bool {
        let c = Array(compact(code).unicodeScalars)
        guard c.count == 20, c[0] == "L", c[1] == "T" else { return false }
        var rem = 0
        for u in Array(c[4...]) + Array(c[..<4]) {
            let v: Int
            switch u.value {
            case 48...57: v = Int(u.value) - 48
            case 65...90: v = Int(u.value) - 55
            default: return false
            }
            rem = v > 9 ? (rem * 100 + v) % 97 : (rem * 10 + v) % 97
        }
        return rem == 1
    }

    /// Lists what a code is valid as. The list is empty when the code is valid as nothing.
    public static func kinds(_ code: String) -> [Kind] {
        var out: [Kind] = []
        if isPersonalCode(code) { out.append(.personal) }
        if isCompanyCode(code) { out.append(.company) }
        if isVatNumber(code) { out.append(.vat) }
        if isIban(code) { out.append(.iban) }
        return out
    }

    // MARK: - Internals

    private static let century: [Int: Int] = [1: 1800, 2: 1800, 3: 1900, 4: 1900, 5: 2000, 6: 2000]

    /// ASCII digits only; `nil` for an empty string or any other character.
    static func digits(_ s: String) -> [Int]? {
        var out: [Int] = []
        for u in s.unicodeScalars {
            guard u.value >= 48, u.value <= 57 else { return nil }
            out.append(Int(u.value) - 48)
        }
        return out.isEmpty ? nil : out
    }

    /// The shared check digit rule: weights 1 to 9, then 3 to 9, 1, 2 if the
    /// first pass gives 10.
    static func checkDigit(_ d: [Int]) -> Int {
        func pass(_ shift: Int) -> Int {
            var sum = 0
            for (i, n) in d.enumerated() { sum += (1 + (i + shift) % 9) * n }
            return sum % 11
        }
        let first = pass(0)
        return first != 10 ? first : pass(2) % 10
    }

    static func daysInMonth(_ year: Int, _ month: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2: return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 ? 29 : 28
        default: return 0
        }
    }

    static func compact(_ s: String) -> String {
        String(s.filter { !$0.isWhitespace && $0 != "-" }).uppercased()
    }
}
