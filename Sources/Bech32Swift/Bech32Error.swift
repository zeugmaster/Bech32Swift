import Foundation

/// Errors that can occur during Bech32 encoding/decoding
public enum Bech32Error: Error, LocalizedError, Equatable {
    case invalidBech32Encoding
    case invalidChecksum
    case mixedCase
    case noSeparator
    case invalidCharacter(Character)
    case emptyHRP
    case emptyData
    case invalidLength
    
    public var errorDescription: String? {
        switch self {
        case .invalidBech32Encoding:
            return "Invalid Bech32 encoding"
        case .invalidChecksum:
            return "Bech32 checksum verification failed"
        case .mixedCase:
            return "Bech32 string contains mixed case characters"
        case .noSeparator:
            return "Bech32 string missing '1' separator"
        case .invalidCharacter(let char):
            return "Invalid Bech32 character: '\(char)'"
        case .emptyHRP:
            return "Empty human-readable part"
        case .emptyData:
            return "Empty data part"
        case .invalidLength:
            return "Invalid Bech32 length"
        }
    }
}
