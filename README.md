# Bech32Swift

A pure Swift implementation of the Bech32 encoding format as specified in [BIP-0173](https://github.com/bitcoin/bips/blob/master/bip-0173.mediawiki).

## Features

- ✅ Full Bech32 encoding and decoding
- ✅ Checksum validation
- ✅ Bit conversion utilities (5-bit ↔ 8-bit)
- ✅ Zero dependencies
- ✅ Swift 5.9+
- ✅ Supports iOS 13+, macOS 10.15+, watchOS 6+, tvOS 13+

## Installation

### Swift Package Manager

Add the following to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/Bech32Swift.git", from: "1.0.0")
]
```

Or add it directly in Xcode via File > Add Package Dependencies.

## Usage

### Decoding

```swift
import Bech32Swift

// Decode a Bech32 string
let (hrp, data) = try Bech32.decode("bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4")
print("HRP: \(hrp)")  // "bc"
print("Data: \(data.hexEncodedString())")

// Decode and keep the raw 5-bit data
let decoded = try Bech32.decodeRaw("bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4")
print("HRP: \(decoded.hrp)")
print("5-bit data: \(decoded.data)")
```

### Encoding

```swift
import Bech32Swift

// Encode data into Bech32
let data = Data([0x75, 0x1e, 0x76, 0xe8, 0x19, 0x91, 0x96, 0xd4, 0x54, 0x94, 0x1c, 0x45, 0xd1, 0xb3, 0xa3, 0x23, 0xf1, 0x43, 0x3b, 0xd6])
let encoded = try Bech32.encode(hrp: "bc", data: data)
print(encoded)  // "bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4"

// Encode raw 5-bit data
let fiveBitData: [UInt8] = [0, 14, 20, 15, 7, 13, 26, 0, 25, 18, 6, 11, 13, 8, 21, 4, 20, 3, 17, 2, 29, 3, 12, 29, 3, 4, 15, 24, 20, 6, 14, 30, 22]
let encoded2 = try Bech32.encodeRaw(hrp: "bc", data: fiveBitData)
```

### Bit Conversion Utilities

```swift
import Bech32Swift

// Convert 8-bit bytes to 5-bit groups
let bytes: [UInt8] = [0xFF, 0xEE, 0xDD]
let fiveBit = try Bech32Utilities.convertBits(data: bytes, fromBits: 8, toBits: 5, pad: true)

// Convert 5-bit groups back to 8-bit bytes
let eightBit = try Bech32Utilities.convertBits(data: fiveBit, fromBits: 5, toBits: 8, pad: false)
```

## Error Handling

The library throws `Bech32Error` for various error conditions:

```swift
do {
    let result = try Bech32.decode("invalid_string")
} catch Bech32Error.invalidChecksum {
    print("Checksum verification failed")
} catch Bech32Error.mixedCase {
    print("String contains mixed case characters")
} catch {
    print("Other error: \(error)")
}
```

Available errors:
- `invalidBech32Encoding` - Invalid encoding format
- `invalidChecksum` - Checksum verification failed
- `mixedCase` - Mixed case characters (not allowed)
- `noSeparator` - Missing '1' separator
- `invalidCharacter(Character)` - Invalid character in string
- `emptyHRP` - Empty human-readable part
- `emptyData` - Empty data part

## Use Cases

This library is useful for:
- Bitcoin address encoding/decoding (Segwit addresses)
- Lightning Network invoices (BOLT #11)
- Any protocol using Bech32 encoding

## License

MIT License

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

