import Foundation

/// Bech32 encoder implementing BIP-0173
public struct Bech32Encoder {
    /// Bech32 character set
    private static let charset = "qpzry9x8gf2tvdw0s3jn54khce6mua7l"
    
    /// Generator values for checksum computation
    private static let generator: [UInt32] = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3]
    
    /// Encode data into a Bech32 string
    /// - Parameters:
    ///   - hrp: The human-readable part
    ///   - data: Array of 5-bit values to encode
    ///   - maximumLength: Optional maximum encoded length. BIP-0173 uses 90
    ///     characters, while BOLT #11 explicitly allows longer strings.
    /// - Returns: A Bech32 encoded string
    /// - Throws: Bech32Error if encoding fails
    public static func encode(hrp: String, data: [UInt8], maximumLength: Int? = nil) throws -> String {
        // Validate HRP
        guard !hrp.isEmpty else {
            throw Bech32Error.emptyHRP
        }

        for char in hrp {
            guard let ascii = char.asciiValue, ascii >= 33 && ascii <= 126 else {
                throw Bech32Error.invalidCharacter(char)
            }
        }

        let hasLower = hrp.contains(where: { $0.isLowercase })
        let hasUpper = hrp.contains(where: { $0.isUppercase })
        if hasLower && hasUpper {
            throw Bech32Error.mixedCase
        }
        
        // Validate all data values are 5-bit
        guard data.allSatisfy({ $0 < 32 }) else {
            throw Bech32Error.invalidBech32Encoding
        }

        if let maximumLength, hrp.count + 1 + data.count + 6 > maximumLength {
            throw Bech32Error.invalidLength
        }
        
        // Create checksum
        let normalizedHRP = hrp.lowercased()
        let checksum = createChecksum(hrp: normalizedHRP, data: data)
        
        // Combine data and checksum
        let combined = data + checksum
        
        // Convert to characters
        var result = hrp + "1"
        let outputCharset = hasUpper ? charset.uppercased() : charset
        for value in combined {
            let index = outputCharset.index(outputCharset.startIndex, offsetBy: Int(value))
            result.append(outputCharset[index])
        }
        
        return result
    }
    
    /// Create the Bech32 checksum
    private static func createChecksum(hrp: String, data: [UInt8]) -> [UInt8] {
        let values = expandHRP(hrp) + data + [0, 0, 0, 0, 0, 0]
        let mod = polymod(values) ^ 1
        
        var checksum: [UInt8] = []
        for i in 0..<6 {
            checksum.append(UInt8((mod >> (5 * (5 - i))) & 31))
        }
        return checksum
    }
    
    /// Expand the HRP for checksum computation
    private static func expandHRP(_ hrp: String) -> [UInt8] {
        var result: [UInt8] = []
        for char in hrp {
            let value = char.asciiValue ?? 0
            result.append(value >> 5)
        }
        result.append(0)
        for char in hrp {
            let value = char.asciiValue ?? 0
            result.append(value & 0x1f)
        }
        return result
    }
    
    /// Compute the Bech32 polymod
    private static func polymod(_ values: [UInt8]) -> UInt32 {
        var chk: UInt32 = 1
        for value in values {
            let top = chk >> 25
            chk = (chk & 0x1ffffff) << 5 ^ UInt32(value)
            for i in 0..<5 {
                if ((top >> i) & 1) != 0 {
                    chk ^= generator[i]
                }
            }
        }
        return chk
    }
}
