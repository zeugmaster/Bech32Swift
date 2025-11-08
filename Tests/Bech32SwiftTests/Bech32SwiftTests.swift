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
}

