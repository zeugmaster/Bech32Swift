import Foundation

/// Utilities for converting Bech32 5-bit groups to/from 8-bit bytes
public struct Bech32Utilities {
    /// Convert from 5-bit groups to 8-bit bytes (or vice versa)
    /// - Parameters:
    ///   - data: Array of input values
    ///   - fromBits: Number of bits per input value
    ///   - toBits: Number of bits per output value
    ///   - pad: Whether to pad the result
    /// - Returns: Array of converted values
    /// - Throws: Bech32Error if encoding is invalid
    public static func convertBits(data: [UInt8], fromBits: Int, toBits: Int, pad: Bool) throws -> [UInt8] {
        var accumulator: UInt32 = 0
        var bits: Int = 0
        var result: [UInt8] = []
        let maxValue = (1 << toBits) - 1
        
        for value in data {
            guard value < (1 << fromBits) else {
                throw Bech32Error.invalidBech32Encoding
            }
            
            accumulator = (accumulator << fromBits) | UInt32(value)
            bits += fromBits
            
            while bits >= toBits {
                bits -= toBits
                result.append(UInt8((accumulator >> bits) & UInt32(maxValue)))
            }
        }
        
        if pad {
            if bits > 0 {
                result.append(UInt8((accumulator << (toBits - bits)) & UInt32(maxValue)))
            }
        } else {
            // Verify canonical padding. Without padding, a leftover group that
            // could still contain another source value is non-canonical, and any
            // remaining bits must be zero.
            if fromBits > toBits && bits >= fromBits {
                throw Bech32Error.invalidBech32Encoding
            }
            if bits > 0 {
                let paddingMask = UInt32((1 << bits) - 1)
                if (accumulator & paddingMask) != 0 {
                    throw Bech32Error.invalidBech32Encoding
                }
            }
        }
        
        return result
    }
    
    /// Parse a big-endian integer from 5-bit data
    /// - Parameters:
    ///   - data: Array of 5-bit values
    ///   - bitCount: Number of bits to extract
    /// - Returns: The parsed integer value, or nil if insufficient data, `bitCount`
    ///   is negative or above 64, or the value does not fit in `T`
    public static func parseBigEndianInt<T: FixedWidthInteger>(from data: [UInt8], bitCount: Int) -> T? {
        guard bitCount >= 0, bitCount <= 64, bitCount <= data.count * 5 else {
            return nil
        }

        // Shift in only the leading bitCount bits so nothing overflows the UInt64.
        var accumulator: UInt64 = 0
        var remaining = bitCount
        for value in data where remaining > 0 {
            let take = min(5, remaining)
            accumulator = (accumulator << take) | UInt64(value >> (5 - take))
            remaining -= take
        }

        return T(exactly: accumulator)
    }
    
    /// Extract bytes from 5-bit data
    /// - Parameters:
    ///   - data: Array of 5-bit values
    ///   - byteCount: Number of bytes to extract
    /// - Returns: Data containing the extracted bytes
    /// - Throws: Bech32Error if encoding is invalid or insufficient data
    public static func extractBytes(from data: [UInt8], byteCount: Int) throws -> Data {
        let bytes = try convertBits(data: data, fromBits: 5, toBits: 8, pad: false)
        guard bytes.count >= byteCount else {
            throw Bech32Error.invalidBech32Encoding
        }
        return Data(bytes.prefix(byteCount))
    }
    
    /// Convert 5-bit data to bytes without strict length requirement
    /// - Parameter data: Array of 5-bit values
    /// - Returns: Data containing the converted bytes
    /// - Throws: Bech32Error if encoding is invalid
    public static func dataToBytes(_ data: [UInt8]) throws -> Data {
        let bytes = try convertBits(data: data, fromBits: 5, toBits: 8, pad: false)
        return Data(bytes)
    }
}
