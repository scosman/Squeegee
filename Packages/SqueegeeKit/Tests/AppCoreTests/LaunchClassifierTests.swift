import AppCore
import CoreServices
import Foundation
import Testing

@Suite("LaunchClassifier")
struct LaunchClassifierTests {
    /// Builds a core-suite Apple event like the one AppKit receives at launch.
    private func makeLaunchEvent(
        eventID: AEEventID = AEEventID(kAEOpenApplication),
        propData: OSType? = nil
    ) -> NSAppleEventDescriptor {
        let event = NSAppleEventDescriptor(
            eventClass: AEEventClass(kCoreEventClass),
            eventID: eventID,
            targetDescriptor: nil,
            returnID: AEReturnID(kAutoGenerateReturnID),
            transactionID: AETransactionID(kAnyTransactionID)
        )
        if let propData {
            event.setParam(
                NSAppleEventDescriptor(enumCode: propData),
                forKeyword: AEKeyword(keyAEPropData)
            )
        }
        return event
    }

    // MARK: - classify

    @Test func loginItemMarkClassifiesAsLoginItem() {
        let event = makeLaunchEvent(propData: OSType(keyAELaunchedAsLogInItem))
        #expect(LaunchClassifier.classify(launchEvent: event) == .loginItem)
    }

    @Test func noEventClassifiesAsUser() {
        #expect(LaunchClassifier.classify(launchEvent: nil) == .user)
    }

    @Test func openEventWithoutPropDataClassifiesAsUser() {
        #expect(LaunchClassifier.classify(launchEvent: makeLaunchEvent()) == .user)
    }

    @Test func openEventWithOtherPropDataClassifiesAsUser() {
        let event = makeLaunchEvent(propData: OSType(keyAELaunchedAsServiceItem))
        #expect(LaunchClassifier.classify(launchEvent: event) == .user)
    }

    @Test func reopenEventClassifiesAsUser() {
        let event = makeLaunchEvent(
            eventID: AEEventID(kAEReopenApplication),
            propData: OSType(keyAELaunchedAsLogInItem)
        )
        #expect(LaunchClassifier.classify(launchEvent: event) == .user)
    }

    // MARK: - shouldShowWindow

    @Test func userLaunchShowsWindow() {
        #expect(LaunchClassifier.shouldShowWindow(for: .user))
    }

    @Test func loginItemLaunchHidesWindow() {
        #expect(!LaunchClassifier.shouldShowWindow(for: .loginItem))
    }
}
