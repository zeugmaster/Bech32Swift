import XCTest
@testable import Bech32Swift

final class Bech32SwiftTests: XCTestCase {
    func testDecodeValidBech32Raw() throws {
        // Test raw decoding (returns 5-bit data)
        let testString = "bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4"
        let decoded = try Bech32.decodeRaw(testString)
        
        XCTAssertEqual(decoded.hrp, "bc")
        XCTAssertFalse(decoded.data.isEmpty)
        XCTAssertTrue(decoded.data.allSatisfy { $0 < 32 }) // All 5-bit values
    }
    
    func testDecodeInvalidChecksum() {
        let invalidString = "bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t5"
        
        XCTAssertThrowsError(try Bech32.decodeRaw(invalidString)) { error in
            XCTAssertEqual(error as? Bech32Error, Bech32Error.invalidChecksum)
        }
    }
    
    func testDecodeMixedCase() {
        let mixedCaseString = "BC1QW508D6QEJXTdg4y5r3zarvary0c5xw7kv8f3t4"
        
        XCTAssertThrowsError(try Bech32.decodeRaw(mixedCaseString)) { error in
            XCTAssertEqual(error as? Bech32Error, Bech32Error.mixedCase)
        }
    }
    
    func testEncodeAndDecodeRaw() throws {
        let hrp = "test"
        // Use 5-bit values directly
        let fiveBitData: [UInt8] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
        
        let encoded = try Bech32.encodeRaw(hrp: hrp, data: fiveBitData)
        let decoded = try Bech32.decodeRaw(encoded)
        
        XCTAssertEqual(hrp, decoded.hrp)
        XCTAssertEqual(fiveBitData, decoded.data)
    }

    func testUppercaseHRPProducesUppercaseString() throws {
        let encoded = try Bech32.encodeRaw(hrp: "BC", data: [0, 14, 20, 15])

        XCTAssertEqual(encoded, encoded.uppercased())

        let decoded = try Bech32.decodeRaw(encoded)
        XCTAssertEqual(decoded.hrp, "bc")
        XCTAssertEqual(decoded.data, [0, 14, 20, 15])
    }

    func testMixedCaseHRPRejectedWhenEncoding() {
        XCTAssertThrowsError(try Bech32.encodeRaw(hrp: "bC", data: [1])) { error in
            XCTAssertEqual(error as? Bech32Error, Bech32Error.mixedCase)
        }
    }

    func testInvalidHRPCharacterRejected() {
        XCTAssertThrowsError(try Bech32.encodeRaw(hrp: "bc\u{7f}", data: [1])) { error in
            XCTAssertEqual(error as? Bech32Error, Bech32Error.invalidCharacter("\u{7f}"))
        }
    }

    func testOptionalLengthLimit() {
        let valid = "an83characterlonghumanreadablepartthatcontainsthenumber1andtheexcludedcharactersbio1tt5tgs"
        let tooLong = "an84characterslonghumanreadablepartthatcontainsthenumber1andtheexcludedcharactersbio1569pvx"
        XCTAssertNoThrow(try Bech32.decodeRaw(valid, maximumLength: 90))
        XCTAssertNoThrow(try Bech32.decodeRaw(tooLong))
        XCTAssertThrowsError(try Bech32.decodeRaw(tooLong, maximumLength: 90)) { error in
            XCTAssertEqual(error as? Bech32Error, Bech32Error.invalidLength)
        }
    }

    func testConvertBitsRejectsNonCanonicalUnpaddedGroups() {
        XCTAssertThrowsError(try Bech32Utilities.convertBits(data: [255], fromBits: 8, toBits: 5, pad: false)) { error in
            XCTAssertEqual(error as? Bech32Error, Bech32Error.invalidBech32Encoding)
        }
    }

    func testParseBigEndianIntBounds() {
        let ones12 = [UInt8](repeating: 31, count: 12)
        let ones13 = [UInt8](repeating: 31, count: 13)

        // Used to trap: 1 << 65 is 0 on UInt64, then 0 - 1 overflows.
        XCTAssertNil(Bech32Utilities.parseBigEndianInt(from: ones13, bitCount: 65) as UInt64?)
        XCTAssertNil(Bech32Utilities.parseBigEndianInt(from: ones12, bitCount: -1) as UInt64?)
        XCTAssertNil(Bech32Utilities.parseBigEndianInt(from: ones12, bitCount: 61) as UInt64?)

        XCTAssertEqual(Bech32Utilities.parseBigEndianInt(from: ones12, bitCount: 60) as UInt64?, (1 << 60) - 1)
        XCTAssertEqual(Bech32Utilities.parseBigEndianInt(from: ones13, bitCount: 64) as UInt64?, .max)
        // Leading 64 of 65 bits: the top bit must not be shifted out.
        let topBit = [UInt8(1)] + [UInt8](repeating: 0, count: 12)
        XCTAssertEqual(Bech32Utilities.parseBigEndianInt(from: topBit, bitCount: 64) as UInt64?, 1 << 59)
        XCTAssertEqual(Bech32Utilities.parseBigEndianInt(from: [0b10101, 0b11000], bitCount: 7) as UInt64?, 0b1010111)
        XCTAssertEqual(Bech32Utilities.parseBigEndianInt(from: [], bitCount: 0) as UInt64?, 0)

        // Values that do not fit the requested type return nil instead of trapping.
        XCTAssertNil(Bech32Utilities.parseBigEndianInt(from: ones13, bitCount: 64) as Int?)
        XCTAssertNil(Bech32Utilities.parseBigEndianInt(from: [31, 31], bitCount: 10) as UInt8?)
        XCTAssertEqual(Bech32Utilities.parseBigEndianInt(from: [31, 31], bitCount: 8) as UInt8?, 0xff)
    }
}
