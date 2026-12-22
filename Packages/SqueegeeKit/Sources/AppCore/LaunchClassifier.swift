import CoreServices
import Foundation

/// Classifies a launch as user-initiated or login-item, and decides
/// whether the main window should open.
///
/// macOS marks a login-item launch, including one registered with
/// `SMAppService.mainApp`, in the `kAEOpenApplication` Apple event: the
/// `keyAEPropData` parameter holds the enum code `keyAELaunchedAsLogInItem`
/// ('lgit'). 'lgit' is that parameter's **value**. It is not a parameter
/// keyword, so looking it up with `paramDescriptor(forKeyword:)` always
/// returns `nil`.
///
/// The classifier **fails open**: any other event, or no event, is a
/// user-initiated launch and shows the window.
///
/// Failure modes:
/// - **False negative** (login launch not detected → window opens):
///   Visible but harmless — the user can close the window.
/// - **False positive** (user launch treated as login → window hidden):
///   The user sees nothing happen — confusing and bad. This direction is
///   avoided by the fail-open default.
public enum LaunchClassifier: Sendable {
    /// The kind of launch that started the process.
    public enum LaunchKind: Sendable, Equatable {
        /// A user opened the app (Dock, Finder, Spotlight, Launchpad,
        /// `open`, Xcode Run).
        case user
        /// The system started the app at login via SMAppService.mainApp.
        case loginItem
    }

    /// Classify a launch from the Apple event that started the app.
    ///
    /// - Parameter launchEvent: `NSAppleEventManager.currentAppleEvent`, read
    ///   during `applicationDidFinishLaunching`. It is `nil` before then (in
    ///   `applicationWillFinishLaunching`) and after AppKit handles the event.
    /// - Returns: `.loginItem` when the event carries the login-item mark;
    ///   `.user` otherwise (fail-open).
    public static func classify(launchEvent: NSAppleEventDescriptor?) -> LaunchKind {
        guard let launchEvent,
              launchEvent.eventClass == AEEventClass(kCoreEventClass),
              launchEvent.eventID == AEEventID(kAEOpenApplication),
              let propData = launchEvent.paramDescriptor(forKeyword: AEKeyword(keyAEPropData)),
              propData.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
        else {
            return .user
        }
        return .loginItem
    }

    /// Whether the main window should open for a given launch kind.
    ///
    /// User launches show the window at the current route (Onboarding or
    /// Settings). Login-item launches start silently — menu bar only.
    public static func shouldShowWindow(for kind: LaunchKind) -> Bool {
        kind == .user
    }
}
