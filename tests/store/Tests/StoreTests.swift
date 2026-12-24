// Buys every Mirror Drop product through StoreKit's local test store and checks what the player gets:
// packs unlock, continues are credited exactly once, every transaction is finished, VIP turns on,
// Ask to Buy waits, a cancel stays quiet, failures read as plain sentences, Restore works and refunds take access away.
import XCTest
import StoreKit
import StoreKitTest
import LinkPresentation
import UIKit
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
        SaveVault.write("md.continues.pending", nil)   // and the Keychain copies, so nothing carries over from another test
        SaveVault.write("md.continues.seen", nil)
        await Store.shared.refresh()
        if !StoreTests.ready { try await StoreTests.waitForTheTestStore(); session.clearTransactions(); return try await freshStore() }
        return session
    }

    /// On a simulator that has only just started, the test store's first purchase can come back unverified: the simulator has not yet
    /// settled its trust in the store's own certificate ("failedToVerifyCertificateChain"). One throwaway purchase is made straight
    /// through StoreKit, and repeated until it verifies, before any test begins. Nothing of the app's is involved or excused.
    @MainActor private static var ready = false
    @MainActor private static func waitForTheTestStore() async throws {
        for n in 1...30 {
            if let product = try? await Product.products(for: ["mirrordrop.continues.1"]).first, let result = try? await product.purchase(),
               case .success(let check) = result, case .verified(let transaction) = check {
                await transaction.finish(); ready = true; print("test store ready at try \(n)"); return
            }
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        ready = true   // never verified: let the tests run and say what is wrong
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

    /// A cancel never shows an error, whichever StoreKit layer reports it; offline and restricted phones get plain sentences.
    /// (StoreKit 2 reports a real cancel as .userCancelled, which buy() turns into "cancelled" too.)
    @MainActor func testCancelAndOfflineWording() {
        XCTAssertEqual(Store.message(for: StoreKitError.userCancelled), "cancelled")
        XCTAssertEqual(Store.message(for: SKError(.paymentCancelled)), "cancelled")
        XCTAssertEqual(Store.message(for: StoreKitError.networkError(URLError(.notConnectedToInternet))), "You're offline. Connect to the internet and try again.")
        XCTAssertEqual(Store.message(for: URLError(.timedOut)), "You're offline. Connect to the internet and try again.")
        XCTAssertEqual(Store.message(for: SKError(.paymentNotAllowed)), Store.notAllowed)
        XCTAssertEqual(Store.message(for: Product.PurchaseError.purchaseNotAllowed), Store.notAllowed)
        XCTAssertEqual(Store.message(for: NSError(domain: "ASDErrorDomain", code: 9999)), "The App Store couldn't finish this. Please try again.")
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
        for _ in 0..<20 where Store.shared.tier != 0 { // the refund reaches StoreKit a moment later, as it would through Transaction.updates
            try await Task.sleep(nanoseconds: 250_000_000)
            await Store.shared.refresh()
        }
        XCTAssertEqual(Store.shared.tier, 0)
    }
}

/// The Keychain copy of the save: what makes continues, shards and bests survive deleting the app.
final class SaveVaultTests: XCTestCase {
    @MainActor func testWriteReadOverwriteDelete() {
        let key = "md.test.vault"
        SaveVault.write(key, nil)
        XCTAssertNil(SaveVault.read(key))
        SaveVault.write(key, "{\"cont\":7,\"sh\":12405}")
        XCTAssertEqual(SaveVault.read(key), "{\"cont\":7,\"sh\":12405}", "the Keychain didn't keep the save")
        SaveVault.write(key, "{\"cont\":9}")
        XCTAssertEqual(SaveVault.read(key), "{\"cont\":9}", "an update didn't replace the old save")
        SaveVault.write(key, nil)
        XCTAssertNil(SaveVault.read(key), "a delete left the save behind")
    }

    /// paid continues waiting to be saved by the game come back from the Keychain when the app's own storage is gone
    /// (what a reinstall looks like)
    @MainActor func testWaitingContinuesSurviveLosingTheAppsStorage() {
        Store.shared.ackContinues(Store.shared.pendingContinues)
        SaveVault.write("md.continues.pending", "4")
        UserDefaults.standard.removeObject(forKey: "md.continues.pending")
        XCTAssertEqual(Store.shared.pendingContinues, 4)
        Store.shared.ackContinues(4)
        XCTAssertEqual(Store.shared.pendingContinues, 0)
        XCTAssertEqual(SaveVault.read("md.continues.pending"), "0")
    }
}

/// The share sheet's items: the card is a real picture with a rich preview, and the App Store link arrives exactly once
/// wherever the card goes (its own item in Messages and Mail, written into the text everywhere else).
final class ShareItemTests: XCTestCase {
    @MainActor func testLinkArrivesExactlyOnce() throws {
        let url = try XCTUnwrap(URL(string: "https://apps.apple.com/app/id6740012345"))
        let sheet = UIActivityViewController(activityItems: [], applicationActivities: nil)
        let text = ShareText(text: "New best: 128 in Mirror Drop. Can you beat it?", url: url), link = ShareURL(url: url)
        for type in [UIActivity.ActivityType.message, .mail] {
            XCTAssertEqual(text.activityViewController(sheet, itemForActivityType: type) as? String, "New best: 128 in Mirror Drop. Can you beat it?")
            XCTAssertEqual(link.activityViewController(sheet, itemForActivityType: type) as? URL, url)
        }
        for type in [UIActivity.ActivityType.copyToPasteboard, .airDrop, UIActivity.ActivityType("net.whatsapp.WhatsApp.ShareExtension")] {
            XCTAssertEqual(text.activityViewController(sheet, itemForActivityType: type) as? String, "New best: 128 in Mirror Drop. Can you beat it? " + url.absoluteString)
            XCTAssertNil(link.activityViewController(sheet, itemForActivityType: type))
        }
    }

    @MainActor func testCardIsAPictureWithAPreview() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 50)).image { ctx in UIColor.systemPink.setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 40, height: 50)) }
        let card = ShareCard(image: image, title: "Mirror Drop · 128", url: URL(string: "https://apps.apple.com/app/id6740012345"))
        let sheet = UIActivityViewController(activityItems: [], applicationActivities: nil)
        XCTAssertTrue(card.activityViewController(sheet, itemForActivityType: .saveToCameraRoll) is UIImage)
        XCTAssertEqual(card.activityViewController(sheet, subjectForActivityType: .mail), "Mirror Drop · 128")
        let meta = try XCTUnwrap(card.activityViewControllerLinkMetadata(sheet))
        XCTAssertEqual(meta.title, "Mirror Drop · 128")
        XCTAssertNotNil(meta.imageProvider)
    }

    func testPhotosPermissionTextIsInTheApp() {
        XCTAssertNotNil(Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription"), "Save Image would close the app without it")
    }
}
