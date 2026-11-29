// Buys every Mirror Drop product through StoreKit's local test store and checks what the player gets:
// packs unlock, continues are credited exactly once, every transaction is finished, VIP turns on,
// Ask to Buy waits, a cancel stays quiet, failures read as plain sentences, Restore works and refunds take access away.
import XCTest
import StoreKit
import StoreKitTest
@testable import MirrorDrop

final class StoreTests: XCTestCase {

    /// A clean test store for each test: no earlier purchases, no dialogs, no saved continues.
    @MainActor private func freshStore() async throws -> SKTestSession {
        let url = try XCTUnwrap(Bundle(for: StoreTests.self).url(forResource: "Products", withExtension: "storekit"), "Products.storekit is missing")
        let session = try SKTestSession(contentsOf: url)
        session.resetToDefaultState()
        session.disableDialogs = true
        session.clearTransactions()
        UserDefaults.standard.removeObject(forKey: "md.continues.pending")
        UserDefaults.standard.removeObject(forKey: "md.continues.seen")
        await Store.shared.refresh()
        return session
    }

    @MainActor private func assertNothingUnfinished(_ line: UInt = #line) async {
        var open: [String] = []
        for await result in Transaction.unfinished { if case .verified(let t) = result { open.append(t.productID) } }
        XCTAssertEqual(open, [], "transactions left unfinished", line: line)
    }

    @MainActor func testEveryProductLoads() async throws {
        let session = try await freshStore(); _ = session
        await Store.shared.loadProducts()
        let wanted = Store.baseIds + Store.vipIds + Array(Store.continueIds.keys)
        XCTAssertEqual(wanted.filter { Store.shared.products[$0] == nil }, [], "products the game asks for but the store doesn't have")
    }

    @MainActor func testPacksUnlockAndUpgrade() async throws {
        let session = try await freshStore(); _ = session
        var (tier, err) = await Store.shared.buy("mirrordrop.plus")
        XCTAssertNil(err); XCTAssertEqual(tier, 1)
        (tier, err) = await Store.shared.buy("mirrordrop.upgrade.max.from.plus")
        XCTAssertNil(err); XCTAssertEqual(tier, 3)
        (tier, err) = await Store.shared.buy("mirrordrop.upgrade.supporter.from.max")
        XCTAssertNil(err); XCTAssertEqual(tier, 4)
        XCTAssertEqual(Store.shared.status["tier"] as? Int, 4)
        await assertNothingUnfinished()
    }

    @MainActor func testContinuesAreCreditedOnceAndFinished() async throws {
        let session = try await freshStore(); _ = session
        var total = 0
        for (id, n) in Store.continueIds.sorted(by: { $0.value < $1.value }) {
            let (_, err) = await Store.shared.buy(id)
            XCTAssertNil(err, id)
            total += n
            XCTAssertEqual(Store.shared.pendingContinues, total, id)
        }
        XCTAssertEqual(total, 38)
        await Store.shared.finishUnfinished()          // a second look at the same purchases must not count them again
        XCTAssertEqual(Store.shared.pendingContinues, 38)
        Store.shared.ackContinues(38)                   // the game saved them
        XCTAssertEqual(Store.shared.pendingContinues, 0)
        await assertNothingUnfinished()
    }

    @MainActor func testVipSubscription() async throws {
        let session = try await freshStore(); _ = session
        let (_, err) = await Store.shared.buy("mirrordrop.vip.monthly")
        XCTAssertNil(err)
        XCTAssertTrue(Store.shared.vip)
        XCTAssertNotNil(Store.shared.vipUntil)
        XCTAssertEqual(Store.shared.status["vip"] as? Bool, true)
        XCTAssertEqual(Store.shared.tier, 0, "VIP never changes the packs")
        await assertNothingUnfinished()
    }

    @MainActor func testAskToBuyWaitsForApproval() async throws {
        let session = try await freshStore()
        session.askToBuyEnabled = true
        let (tier, err) = await Store.shared.buy("mirrordrop.pro")
        XCTAssertEqual(tier, 0)
        XCTAssertTrue(err?.hasPrefix("Waiting for approval") == true, err ?? "nil")
    }

    @MainActor func testCancelStaysQuiet() async throws {
        let session = try await freshStore()
        session.failTransactionsEnabled = true
        session.failureError = .paymentCancelled
        let (tier, err) = await Store.shared.buy("mirrordrop.max")
        XCTAssertEqual(tier, 0)
        XCTAssertEqual(err, "cancelled", "a cancel must not show an error")
    }

    @MainActor func testFailureIsAPlainSentence() async throws {
        let session = try await freshStore()
        session.failTransactionsEnabled = true
        session.failureError = .unknown
        let (tier, err) = await Store.shared.buy("mirrordrop.max")
        XCTAssertEqual(tier, 0)
        let message = try XCTUnwrap(err)
        XCTAssertNotEqual(message, "cancelled")
        XCTAssertFalse(message.contains("Error Domain") || message.contains("SKError"), message)
    }

    @MainActor func testRestore() async throws {
        let session = try await freshStore(); _ = session
        _ = await Store.shared.buy("mirrordrop.max")
        _ = await Store.shared.buy("mirrordrop.vip.monthly")
        let problem = await Store.shared.restore()
        print("restore answered:", problem ?? "ok")
        XCTAssertNotEqual(problem, "cancelled")
        XCTAssertEqual(Store.shared.tier, 3)
        XCTAssertTrue(Store.shared.vip)
    }

    @MainActor func testRefundTakesAccessAway() async throws {
        let session = try await freshStore()
        _ = await Store.shared.buy("mirrordrop.max")
        XCTAssertEqual(Store.shared.tier, 3)
        let t = try XCTUnwrap(session.allTransactions().first { $0.productIdentifier == "mirrordrop.max" })
        try session.refundTransaction(identifier: t.identifier)
        await Store.shared.refresh()
        XCTAssertEqual(Store.shared.tier, 0)
    }
}
