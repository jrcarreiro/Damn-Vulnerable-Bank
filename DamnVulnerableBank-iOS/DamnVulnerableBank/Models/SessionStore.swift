import Foundation

enum SessionStore {
    private static let jwtSuite = "jwt"
    private static let apiSuite = "apiurl"

    private static var jwtDefaults: UserDefaults {
        UserDefaults(suiteName: jwtSuite) ?? .standard
    }

    private static var apiDefaults: UserDefaults {
        UserDefaults(suiteName: apiSuite) ?? .standard
    }

    static var isLoggedIn: Bool {
        get { jwtDefaults.bool(forKey: "isloggedin") }
        set { jwtDefaults.set(newValue, forKey: "isloggedin") }
    }

    static var accessToken: String? {
        get { jwtDefaults.string(forKey: "accesstoken") }
        set { jwtDefaults.set(newValue, forKey: "accesstoken") }
    }

    static var apiURL: String? {
        get { apiDefaults.string(forKey: "apiurl") }
        set { apiDefaults.set(newValue, forKey: "apiurl") }
    }

    static func logout() {
        isLoggedIn = false
    }
}
