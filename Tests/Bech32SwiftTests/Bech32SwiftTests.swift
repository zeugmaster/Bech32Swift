import XCTest
@testable import Bech32Swift

final class Bech32SwiftTests: XCTestCase {
    func testDecodeValidBech32() throws {
        // Test vector from BIP-173
        let testString = "bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4"
        let (hrp, data) = try Bech32.decode(testString)
        
        XCTAssertEqual(hrp, "bc")
        XCTAssertEqual(data.count, 20)
    }
    
    func testDecodeInvalidChecksum() {
        let invalidString = "bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t5"
        
        XCTAssertThrowsError(try Bech32.decode(invalidString)) { error in
            XCTAssertEqual(error as? Bech32Error, Bech32Error.invalidChecksum)
        }
    }
    
    func testDecodeMixedCase() {
        let mixedCaseString = "BC1QW508D6QEJXTdg4y5r3zarvary0c5xw7kv8f3t4"
        
        XCTAssertThrowsError(try Bech32.decode(mixedCaseString)) { error in
            XCTAssertEqual(error as? Bech32Error, Bech32Error.mixedCase)
        }
    }
    
    func testEncodeAndDecode() throws {
        let hrp = "test"
        let data = Data([0x01, 0x02, 0x03, 0x04, 0x05])
        
        let encoded = try Bech32.encode(hrp: hrp, data: data)
        let (decodedHrp, decodedData) = try Bech32.decode(encoded)
        
        XCTAssertEqual(hrp, decodedHrp)
        XCTAssertEqual(data, decodedData)
    }
    
    func testConvertBits() throws {
        // Test 8-bit to 5-bit conversion
        let bytes: [UInt8] = [0xFF, 0xEE, 0xDD]
        let fiveBit = try Bech32Utilities.convertBits(data: bytes, fromBits: 8, toBits: 5, pad: true)
        
        XCTAssertFalse(fiveBit.isEmpty)
        XCTAssertTrue(fiveBit.allSatisfy { $0 < 32 })
    }
}

