import SwiftUI

/// Root navigation. The app's main flow is a single-stack input → decode →
/// reply → iterate; the Library and Settings live behind toolbar buttons.
struct RootView: View {
    @EnvironmentObject var app: AppStore

    var body: some View {
        ZStack {
            DecodeTheme.surface.ignoresSafeArea()
            content
        }
        .preferredColorScheme(nil)
    }

    @ViewBuilder
    private var content: some View {
        #if DEBUG
        if let stop = ScreenshotMode.current {
            ScreenshotRoot(stop: stop)
                .onAppear { ScreenshotMode.seed(into: app) }
        } else {
            normalRoot
        }
        #else
        normalRoot
        #endif
    }

    @ViewBuilder
    private var normalRoot: some View {
        if !app.hasSeenOnboarding {
            OnboardingView()
                .transition(.opacity)
        } else {
            NavigationStack {
                InputView()
            }
        }
    }
}

#if DEBUG

/// A debug-only root that jumps straight to a single screen. Triggered by
/// launch args so we can take screenshots without driving the UI. Lives
/// behind `#if DEBUG` so it's stripped from release builds.
enum ScreenshotMode: String {
    case input, decoded, reply, iteration, iterationOutcome,
         library, libraryAdd, libraryForget,
         settings, paywall,
         onboard1, onboard2, onboard3

    static var current: ScreenshotMode? {
        for arg in ProcessInfo.processInfo.arguments {
            if arg.hasPrefix("--screenshot=") {
                let raw = String(arg.dropFirst("--screenshot=".count))
                return ScreenshotMode(rawValue: raw)
            }
        }
        return nil
    }

    /// Pre-populate AppStore with a deterministic sample so the screen has
    /// real content to render.
    @MainActor
    static func seed(into app: AppStore) {
        guard let stop = current else { return }
        if stop != .onboard1 && stop != .onboard2 && stop != .onboard3 {
            app.hasSeenOnboarding = true
        }
        let r = app.store.relationships.first(where: { $0.role == .momChinese })
            ?? app.store.relationships[0]
        app.selectedRelationshipId = r.id
        switch stop {
        case .input, .library, .settings, .paywall,
             .libraryAdd, .libraryForget,
             .onboard1, .onboard2, .onboard3:
            break
        case .decoded, .reply, .iteration, .iterationOutcome:
            let sample = "妈，今天吃什么？随便。"
            app.currentDecoded = DecodeEngine.decode(sample, relationship: r)
            app.currentDrafts = ReplyEngine.generateAll(for: sample, relationship: r)
            if app.store.history(for: r.id).isEmpty,
               let cur = app.currentDecoded {
                app.store.append(decoded: cur)
            }
        }
    }
}

private struct ScreenshotRoot: View {
    @EnvironmentObject var app: AppStore
    let stop: ScreenshotMode

    var body: some View {
        switch stop {
        case .input:
            NavigationStack { InputView() }
        case .decoded:
            NavigationStack { DecodedView() }
        case .reply:
            NavigationStack { ReplyComposerView() }
        case .iteration:
            NavigationStack { IterationView(tone: .warmer) }
        case .iterationOutcome:
            NavigationStack { IterationView(tone: .warmer, autoRunOnAppear: true) }
        case .library:
            NavigationStack { RelationshipLibraryView() }
        case .libraryAdd:
            NavigationStack { RelationshipLibraryView(autoOpenAddSheet: true) }
        case .libraryForget:
            NavigationStack { RelationshipLibraryView(autoOpenForgetAlert: true) }
        case .settings:
            NavigationStack { SettingsView() }
        case .paywall:
            PaywallView()
        case .onboard1:
            OnboardingView(initialPage: 0)
        case .onboard2:
            OnboardingView(initialPage: 1)
        case .onboard3:
            OnboardingView(initialPage: 2)
        }
    }
}
#endif

#Preview {
    RootView().environmentObject(AppStore())
}
