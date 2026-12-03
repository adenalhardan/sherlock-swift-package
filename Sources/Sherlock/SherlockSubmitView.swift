import SwiftUI

public enum SherlockNavigationStyle: Sendable, Equatable {
    case navigationBar
    case none
}

@MainActor
public struct SherlockSubmitView: View {
    private enum SubmissionPhase {
        case pending
        case submitted

        var closeButtonTitle: String {
            switch self {
            case .pending:
                return "Close"
            case .submitted:
                return "Done"
            }
        }
    }

    private static let portalBackground = Color(
        red: 0xfd / 255,
        green: 0xfd / 255,
        blue: 0xfd / 255
    )
    private static let primaryInk = Color(
        red: 0x18 / 255,
        green: 0x18 / 255,
        blue: 0x18 / 255
    )
    private static let secondaryInk = Color(
        red: 0x60 / 255,
        green: 0x60 / 255,
        blue: 0x60 / 255
    )

    public let configuration: SherlockConfiguration
    public let navigationStyle: SherlockNavigationStyle
    public let onEvent: (@MainActor (SherlockEvent) -> Void)?
    public let onError: (@MainActor (SherlockError) -> Void)?

    @Environment(\.dismiss) private var dismiss
    @StateObject private var session: SherlockWebViewSession
    @State private var submissionPhase: SubmissionPhase = .pending

    public init(
        configuration: SherlockConfiguration,
        navigationStyle: SherlockNavigationStyle = .navigationBar,
        onEvent: (@MainActor (SherlockEvent) -> Void)? = nil,
        onError: (@MainActor (SherlockError) -> Void)? = nil
    ) {
        self.configuration = configuration
        self.navigationStyle = navigationStyle
        self.onEvent = onEvent
        self.onError = onError
        self._session = StateObject(wrappedValue: SherlockWebViewSession(configuration: configuration))
    }

    public init(
        formID: String,
        userID: String,
        submitBehavior: SherlockSubmitBehavior = .showStatus,
        navigationStyle: SherlockNavigationStyle = .navigationBar,
        onEvent: (@MainActor (SherlockEvent) -> Void)? = nil,
        onError: (@MainActor (SherlockError) -> Void)? = nil
    ) {
        self.init(
            configuration: SherlockConfiguration(
                formID: formID,
                userID: userID,
                submitBehavior: submitBehavior
            ),
            navigationStyle: navigationStyle,
            onEvent: onEvent,
            onError: onError
        )
    }

    public var body: some View {
        let content = ZStack {
            Self.portalBackground.ignoresSafeArea()

            switch session.loadState {
            case .loading, .loaded:
                SherlockWebView(
                    session: session,
                    onEvent: handleEvent,
                    onError: onError
                )
                .ignoresSafeArea(.container, edges: .bottom)

                if case .loading = session.loadState {
                    ProgressView()
                        .tint(Self.secondaryInk)
                }
            case .failed(let error):
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(Self.secondaryInk)
                    Text(error.errorDescription ?? "Something went wrong.")
                        .font(.body)
                        .foregroundStyle(Self.primaryInk)
                        .multilineTextAlignment(.center)
                    Button("Try Again") {
                        session.load()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Self.primaryInk)
                }
                .padding(.horizontal, 24)
            }
        }
        .task {
            session.onEvent = handleEvent
            session.onError = onError
            session.load()
        }
        .onDisappear {
            session.teardown()
            onEvent?(.dismissed)
        }

        switch navigationStyle {
        case .navigationBar:
            NavigationStack {
                content
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button(submissionPhase.closeButtonTitle) {
                                dismiss()
                            }
                        }
                    }
            }
        case .none:
            content
        }
    }

    private func handleEvent(_ event: SherlockEvent) {
        if case .submitted = event {
            submissionPhase = .submitted
        }
        onEvent?(event)
        if case .submitted = event, case .dismiss = configuration.submitBehavior {
            dismiss()
        }
    }
}

public extension View {
    func sherlockSubmitSheet(
        isPresented: Binding<Bool>,
        configuration: SherlockConfiguration,
        onEvent: (@MainActor (SherlockEvent) -> Void)? = nil,
        onError: (@MainActor (SherlockError) -> Void)? = nil
    ) -> some View {
        sheet(isPresented: isPresented) {
            SherlockSubmitView(
                configuration: configuration,
                onEvent: onEvent,
                onError: onError
            )
        }
    }

    func sherlockSubmitSheet(
        isPresented: Binding<Bool>,
        formID: String,
        userID: String,
        submitBehavior: SherlockSubmitBehavior = .showStatus,
        onEvent: (@MainActor (SherlockEvent) -> Void)? = nil,
        onError: (@MainActor (SherlockError) -> Void)? = nil
    ) -> some View {
        sherlockSubmitSheet(
            isPresented: isPresented,
            configuration: SherlockConfiguration(
                formID: formID,
                userID: userID,
                submitBehavior: submitBehavior
            ),
            onEvent: onEvent,
            onError: onError
        )
    }
}
