import Foundation

public enum SherlockSubmitBehavior: Sendable, Equatable {
    case showStatus
    case dismiss
}

public struct SherlockConfiguration: Sendable, Equatable {
    public let formID: String
    public let userID: String
    public let submitBehavior: SherlockSubmitBehavior

    public init(
        formID: String,
        userID: String,
        submitBehavior: SherlockSubmitBehavior = .showStatus
    ) {
        self.formID = formID
        self.userID = userID
        self.submitBehavior = submitBehavior
    }

    public var submitURL: URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "portal.gotsherlock.com"
        components.path = "/submit"
        components.queryItems = [
            URLQueryItem(name: "form_id", value: formID),
            URLQueryItem(name: "user_id", value: userID)
        ]
        return components.url!
    }
}
