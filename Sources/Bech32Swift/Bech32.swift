import Foundation

/// Main interface for Bech32 encoding and decoding
public struct Bech32 {
    /// Decode a Bech32 string
    /// - Parameters:
    ///   - string: The Bech32 encoded string
    ///   - maximumLength: Optional maximum encoded length. BIP-0173 uses 90
    ///     characters, while BOLT #11 explicitly allows longer strings.
    /// - Returns: A tuple containing the HRP and decoded data bytes
    /// - Throws: Bech32Error if the string is invalid
    public static func decode(_ string: String, maximumLength: Int? = nil) throws -> (hrp: String, data: Data) {
        let decoded = try Bech32Decoder.decode(string, maximumLength: maximumLength)
        let bytes = try Bech32Utilities.dataToBytes(decoded.data)
        return (decoded.hrp, bytes)
    }
    
    /// Decode a Bech32 string, returning the raw 5-bit data
    /// - Parameters:
    ///   - string: The Bech32 encoded string
    ///   - maximumLength: Optional maximum encoded length. BIP-0173 uses 90
    ///     characters, while BOLT #11 explicitly allows longer strings.
    /// - Returns: DecodedBech32 containing the HRP, 5-bit data, and checksum
    /// - Throws: Bech32Error if the string is invalid
    public static func decodeRaw(_ string: String, maximumLength: Int? = nil) throws -> Bech32Decoder.DecodedBech32 {
        return try Bech32Decoder.decode(string, maximumLength: maximumLength)
    }
    
    /// Encode data into a Bech32 string
    /// - Parameters:
    ///   - hrp: The human-readable part
    ///   - data: The data to encode
    ///   - maximumLength: Optional maximum encoded length. BIP-0173 uses 90
    ///     characters, while BOLT #11 explicitly allows longer strings.
    /// - Returns: A Bech32 encoded string
    /// - Throws: Bech32Error if encoding fails
    public static func encode(hrp: String, data: Data, maximumLength: Int? = nil) throws -> String {
        let fiveBitData = try Bech32Utilities.convertBits(
            data: Array(data),
            fromBits: 8,
            toBits: 5,
            pad: true
        )
        return try Bech32Encoder.encode(hrp: hrp, data: fiveBitData, maximumLength: maximumLength)
    }
    
    /// Encode 5-bit data into a Bech32 string
    /// - Parameters:
    ///   - hrp: The human-readable part
    ///   - data: Array of 5-bit values
    ///   - maximumLength: Optional maximum encoded length. BIP-0173 uses 90
    ///     characters, while BOLT #11 explicitly allows longer strings.
    /// - Returns: A Bech32 encoded string
    /// - Throws: Bech32Error if encoding fails
    public static func encodeRaw(hrp: String, data: [UInt8], maximumLength: Int? = nil) throws -> String {
        return try Bech32Encoder.encode(hrp: hrp, data: data, maximumLength: maximumLength)
    }
}
