import Foundation

struct APIStatus: Decodable {
    let code: Int
    let message: String?
}

struct APIEnvelope<T: Decodable>: Decodable {
    let status: APIStatus
    let data: T
}

struct EncryptedPayload: Codable {
    let enc_data: String
}

struct LoginData: Decodable {
    let accessToken: String
}

struct MessageData: Decodable {
    let message: String?
}

struct ProfileData: Decodable {
    let balance: FlexibleString
    let account_number: FlexibleString
    let username: String
    let is_admin: FlexibleString
}

struct BalanceData: Decodable {
    let account_number: FlexibleString
    let balance: FlexibleString
}

struct BeneficiaryRecord: Decodable, Identifiable {
    var id: String { beneficiary_account_number.value + approved.value }
    let beneficiary_account_number: FlexibleString
    let approved: FlexibleString
}

struct PendingBeneficiaryRecord: Decodable, Identifiable {
    let id: FlexibleString
    let account_number: FlexibleString
    let beneficiary_account_number: FlexibleString
}

struct TransactionRecord: Decodable, Identifiable {
    var id: String { from_account.value + to_account.value + amount.value }
    let from_account: FlexibleString
    let to_account: FlexibleString
    let amount: FlexibleString
}

struct FlexibleString: Decodable, Hashable {
    let value: String

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let string = try? container.decode(String.self) {
            value = string
        } else if let int = try? container.decode(Int.self) {
            value = String(int)
        } else if let double = try? container.decode(Double.self) {
            value = String(Int(double))
        } else if let bool = try? container.decode(Bool.self) {
            value = bool ? "true" : "false"
        } else {
            value = ""
        }
    }
}

enum APIClientError: Error {
    case missingURL
    case invalidResponse
    case server(String)
}

enum APIClient {
    static func healthCheck() async throws -> Bool {
        let url = try endpoint("/api/health/check")
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        let (_, response) = try await URLSession.shared.data(for: request)
        return (response as? HTTPURLResponse)?.statusCode == 200
    }

    static func postEncrypted<T: Decodable>(
        path: String,
        body: [String: Any]?,
        authorized: Bool,
        as type: T.Type
    ) async throws -> APIEnvelope<T> {
        let url = try endpoint(path)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if authorized, let token = SessionStore.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            let json = try JSONSerialization.data(withJSONObject: body)
            let plain = String(data: json, encoding: .utf8) ?? "{}"
            let payload = EncryptedPayload(enc_data: EncryptDecrypt.encrypt(plain))
            request.httpBody = try JSONEncoder().encode(payload)
        }
        let (data, _) = try await URLSession.shared.data(for: request)
        let wrapper = try JSONDecoder().decode(EncryptedPayload.self, from: data)
        let decrypted = EncryptDecrypt.decrypt(wrapper.enc_data)
        print("DECRYPTING: \(decrypted)")
        guard let decryptedData = decrypted.data(using: .utf8) else {
            throw APIClientError.invalidResponse
        }
        return try JSONDecoder().decode(APIEnvelope<T>.self, from: decryptedData)
    }

    static func postEncryptedRaw(
        path: String,
        body: [String: Any]?,
        authorized: Bool
    ) async throws -> String {
        let url = try endpoint(path)
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if authorized, let token = SessionStore.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            let json = try JSONSerialization.data(withJSONObject: body)
            let plain = String(data: json, encoding: .utf8) ?? "{}"
            let payload = EncryptedPayload(enc_data: EncryptDecrypt.encrypt(plain))
            request.httpBody = try JSONEncoder().encode(payload)
        }
        let (data, _) = try await URLSession.shared.data(for: request)
        let wrapper = try JSONDecoder().decode(EncryptedPayload.self, from: data)
        return EncryptDecrypt.decrypt(wrapper.enc_data)
    }

    private static func endpoint(_ path: String) throws -> URL {
        guard let base = SessionStore.apiURL, let url = URL(string: base + path) else {
            throw APIClientError.missingURL
        }
        return url
    }
}
