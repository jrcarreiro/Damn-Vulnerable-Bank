import Foundation

enum EncryptDecrypt {
    static let secret = "amazing"
    static let secretLength = secret.utf16.count

    static func operate(_ input: String) -> String {
        let secretChars = Array(secret.utf16)
        let inputChars = Array(input.utf16)
        var result: [UInt16] = []
        result.reserveCapacity(inputChars.count)
        for i in 0..<inputChars.count {
            result.append(inputChars[i] ^ secretChars[i % secretLength])
        }
        return String(utf16CodeUnits: result, count: result.count)
    }

    static func encrypt(_ input: String) -> String {
        let encoded = operate(input)
        return Data(encoded.utf8).base64EncodedString()
    }

    static func decrypt(_ input: String) -> String {
        guard let data = Data(base64Encoded: input, options: [.ignoreUnknownCharacters]) else {
            return ""
        }
        let decoded = String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)
        return operate(decoded)
    }
}
