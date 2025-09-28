import SwiftUI

// Lightweight hex / rgba parser without UIKit.
enum ColorParsingError: Error { case invalidFormat }

extension Color {
    /// Parses common hex strings: #RGB, #RGBA, #RRGGBB, #RRGGBBAA (case-insensitive)
    init(hex: String) throws {
        let string = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        let scanner = Scanner(string: string)
        var hexNumber: UInt64 = 0

        guard scanner.scanHexInt64(&hexNumber) else {
            throw ColorParsingError.invalidFormat
        }

        let r, g, b, a: Double

        switch string.count {
        case 3: // RGB (12-bit)
            r = Double((hexNumber & 0xF00) >> 8) / 15.0
            g = Double((hexNumber & 0x0F0) >> 4) / 15.0
            b = Double(hexNumber & 0x00F) / 15.0
            a = 1.0
        case 4: // RGBA (16-bit)
            r = Double((hexNumber & 0xF000) >> 12) / 15.0
            g = Double((hexNumber & 0x0F00) >> 8) / 15.0
            b = Double((hexNumber & 0x00F0) >> 4) / 15.0
            a = Double(hexNumber & 0x000F) / 15.0
        case 6: // RRGGBB (24-bit)
            r = Double((hexNumber & 0xFF0000) >> 16) / 255.0
            g = Double((hexNumber & 0x00FF00) >> 8) / 255.0
            b = Double(hexNumber & 0x0000FF) / 255.0
            a = 1.0
        case 8: // RRGGBBAA (32-bit)
            r = Double((hexNumber & 0xFF000000) >> 24) / 255.0
            g = Double((hexNumber & 0x00FF0000) >> 16) / 255.0
            b = Double((hexNumber & 0x0000FF00) >> 8) / 255.0
            a = Double(hexNumber & 0x000000FF) / 255.0
        default:
            throw ColorParsingError.invalidFormat
        }

        self = Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    /// Parses rgba() strings like "rgba(0,0,0,0.4)" or "rgb(255,255,255)"
    init(rgbaString: String) throws {
        let trimmed = rgbaString.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard trimmed.hasPrefix("rgba(") || trimmed.hasPrefix("rgb(") else { throw ColorParsingError.invalidFormat }

        let start = trimmed.firstIndex(of: "(")
        let end = trimmed.lastIndex(of: ")")
        guard let s = start, let e = end, s < e else { throw ColorParsingError.invalidFormat }
        let params = trimmed[trimmed.index(after: s)..<e]
        let parts = params.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count == 3 || parts.count == 4 else { throw ColorParsingError.invalidFormat }

        func toDouble(_ str: String) -> Double? {
            if str.hasSuffix("%"), let v = Double(str.dropLast()) {
                return v / 100.0
            }
            return Double(str)
        }

        guard
            let rInt = Int(parts[0]),
            let gInt = Int(parts[1]),
            let bInt = Int(parts[2])
        else { throw ColorParsingError.invalidFormat }

        let aVal: Double = {
            if parts.count == 4, let a = toDouble(parts[3]) { return a }
            return 1.0
        }()

        self = Color(.sRGB, red: Double(rInt)/255.0, green: Double(gInt)/255.0, blue: Double(bInt)/255.0, opacity: aVal)
    }
}

enum CSSParsing {
    /// Extracts hex colors from a CSS-like string (e.g., linear-gradient)
    static func hexColors(in string: String) -> [String] {
        let pattern = "#(?:[A-Fa-f0-9]{3,8})"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(location: 0, length: (string as NSString).length)
        return regex.matches(in: string, range: range).compactMap { match in
            guard let r = Range(match.range, in: string) else { return nil }
            return String(string[r])
        }
    }
}

