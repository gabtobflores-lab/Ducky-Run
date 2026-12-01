// Replaces the review screenshot on every Mirror Drop in-app purchase, straight through Apple's App Store Connect API.
// Run by fix-screenshots.sh on the Mac. Packs are never deleted: only a review screenshot that is stuck or failed is
// replaced. Apple's own answer is printed for every pack, and if Apple refuses a size the next one is tried.
import Foundation
import CryptoKit

let env = ProcessInfo.processInfo.environment
let keyID = env["KEY_ID"] ?? "", issuer = env["ISSUER_ID"] ?? "", bundleID = env["BUNDLE"] ?? "com.gabtobflores.mirrordrop"
let shots = (env["SHOTS"] ?? "").split(separator: "|").map(String.init), ipadShots = (env["IPADSHOTS"] ?? "").split(separator: "|").map(String.init)   // candidate files, best first
let key: P256.Signing.PrivateKey
do { key = try P256.Signing.PrivateKey(pemRepresentation: try String(contentsOfFile: env["P8"] ?? "", encoding: .utf8)) }
catch { print("✗ Couldn't read the API key file: \(error.localizedDescription)"); exit(1) }

func b64url(_ d: Data) -> String { d.base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "") }
nonisolated(unsafe) var individualKey = issuer.isEmpty // Apple's "Individual" keys sign in without an Issuer ID
func token() throws -> String {
    let now = Int(Date().timeIntervalSince1970) - 30 // a little earlier, in case the Mac's clock runs slightly fast
    let head = try JSONSerialization.data(withJSONObject: ["alg": "ES256", "kid": keyID, "typ": "JWT"])
    let claims: [String: Any] = individualKey ? ["sub": "user", "iat": now, "exp": now + 1100, "aud": "appstoreconnect-v1"]
                                              : ["iss": issuer, "iat": now, "exp": now + 1100, "aud": "appstoreconnect-v1"]
    let body = try JSONSerialization.data(withJSONObject: claims)
    let msg = b64url(head) + "." + b64url(body)
    return msg + "." + b64url(try key.signature(for: Data(msg.utf8)).rawRepresentation)
}
nonisolated(unsafe) var triedIndividual = false
struct AppleError: Error, CustomStringConvertible { let description: String }
func call(_ method: String, _ path: String, _ body: Any? = nil) async throws -> [String: Any] {
    var req = URLRequest(url: URL(string: path.hasPrefix("http") ? path : "https://api.appstoreconnect.apple.com" + path)!)
    req.httpMethod = method
    req.setValue("Bearer \(try token())", forHTTPHeaderField: "Authorization")
    req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    if let body { req.httpBody = try JSONSerialization.data(withJSONObject: body) }
    let (data, resp) = try await URLSession.shared.data(for: req)
    let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
    if code == 401 && !individualKey && !triedIndividual { triedIndividual = true; individualKey = true; return try await call(method, path, body) } // maybe an Individual key
    let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
    if code >= 300 {
        var errs: [String] = []
        for e in json["errors"] as? [[String: Any]] ?? [] {
            errs.append("\(e["code"] ?? "") \(e["detail"] ?? e["title"] ?? "")")
            // Apple's list of what's actually missing ("associated errors"), one per line
            if let assoc = (e["meta"] as? [String: Any])?["associatedErrors"] as? [String: Any] {
                for (_, list) in assoc { for a in list as? [[String: Any]] ?? [] { errs.append("\n      → \(a["detail"] ?? a["title"] ?? a["code"] ?? "")") } }
            }
        }
        throw AppleError(description: "Apple said (\(code)): " + (errs.isEmpty ? String(data: data, encoding: .utf8) ?? "" : errs.joined(separator: "; ")))
    }
    return json
}
func dataOf(_ j: [String: Any]) -> [String: Any]? { j["data"] as? [String: Any] }
func attrs(_ j: [String: Any]?) -> [String: Any] { j?["attributes"] as? [String: Any] ?? [:] }

/// uploads one file as a review screenshot (a pack's, or with sub: true the VIP subscription's) and waits for Apple to check it
func upload(_ file: String, to iap: String, sub: Bool = false) async throws -> (ok: Bool, why: String) {
    let bytes = try Data(contentsOf: URL(fileURLWithPath: file))
    let name = (file as NSString).lastPathComponent
    let kind = sub ? "subscriptionAppStoreReviewScreenshots" : "inAppPurchaseAppStoreReviewScreenshots"
    let owner: [String: Any] = sub ? ["subscription": ["data": ["type": "subscriptions", "id": iap]]]
                                   : ["inAppPurchaseV2": ["data": ["type": "inAppPurchases", "id": iap]]]
    guard let res = dataOf(try await call("POST", "/v1/\(kind)", ["data": [
        "type": kind, "attributes": ["fileName": name, "fileSize": bytes.count], "relationships": owner]])),
          let sid = res["id"] as? String else { return (false, "Apple didn't open an upload for it") }
    for op in attrs(res)["uploadOperations"] as? [[String: Any]] ?? [] {
        let off = op["offset"] as? Int ?? 0, len = op["length"] as? Int ?? bytes.count
        guard let u = URL(string: op["url"] as? String ?? "") else { continue }
        var r = URLRequest(url: u); r.httpMethod = op["method"] as? String ?? "PUT"
        for h in op["requestHeaders"] as? [[String: String]] ?? [] { r.setValue(h["value"], forHTTPHeaderField: h["name"] ?? "") }
        _ = try await URLSession.shared.upload(for: r, from: bytes.subdata(in: off..<min(off + len, bytes.count)))
    }
    let md5 = Insecure.MD5.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
    _ = try await call("PATCH", "/v1/\(kind)/\(sid)", ["data": [
        "type": kind, "id": sid, "attributes": ["uploaded": true, "sourceFileChecksum": md5]]])
    for _ in 0..<30 { // Apple checks the image after the upload; wait for its verdict
        try await Task.sleep(nanoseconds: 2_000_000_000)
        let st = attrs(dataOf(try await call("GET", "/v1/\(kind)/\(sid)")))["assetDeliveryState"] as? [String: Any] ?? [:]
        let state = st["state"] as? String ?? ""
        if state == "COMPLETE" { return (true, "") }
        if state == "FAILED" {
            let errs = (st["errors"] as? [[String: Any]] ?? []).map { "\($0["code"] ?? "") \($0["description"] ?? "")" }.joined(separator: "; ")
            _ = try? await call("DELETE", "/v1/\(kind)/\(sid)")
            return (false, errs.isEmpty ? "Apple rejected it without a reason" : errs)
        }
    }
    return (false, "Apple is still processing it after a minute")
}

/// the version being released (APP_VERSION, default 1.2): reused if it exists, else an unreleased one is renamed, else it is created
let appVersion = env["APP_VERSION"] ?? "1.2"
func ensureVersion(_ appID: String) async throws -> [String: Any]? {
    let versions = (try await call("GET", "/v1/apps/\(appID)/appStoreVersions?filter[platform]=IOS&limit=20"))["data"] as? [[String: Any]] ?? []
    if let v = versions.first(where: { (attrs($0)["versionString"] as? String) == appVersion }) { return v }
    let editable = ["PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED", "INVALID_BINARY"]
    if let v = versions.first(where: { editable.contains(attrs($0)["appStoreState"] as? String ?? "") }), let id = v["id"] as? String {
        return dataOf(try await call("PATCH", "/v1/appStoreVersions/\(id)", ["data": ["type": "appStoreVersions", "id": id, "attributes": ["versionString": appVersion]]])) }
    return dataOf(try await call("POST", "/v1/appStoreVersions", ["data": ["type": "appStoreVersions", "attributes": ["platform": "IOS", "versionString": appVersion, "releaseType": "AFTER_APPROVAL"],
        "relationships": ["app": ["data": ["type": "apps", "id": appID]]]]]))
}
let whatsNew = "Mirror Drop 1.2\n\n• Two new events: Prism, ribbons of living light, and Inferno, a volcano erupting at sunset\n• Cherry Blossom: new water and a spring shore\n• Aurora: smoother than ever\n• Friends through Game Center: friends leaderboard, compare and challenge\n• Statistics and Achievements in your profile\n• Made for iPad and iPhone Duo, in every orientation\n• Smoother events, faster everywhere\n\nStill no ads, no tracking, and it plays fully offline."

/// the App Store category Apple requires: Games (Apple's game subcategories have no "Arcade", which it refused); if Apple
/// refuses a subcategory, fewer are tried, so the primary category is always set
func setCategory(_ infoID: String) async throws {
    let subs = ["GAMES_CASUAL", "GAMES_ACTION"]
    var last: Error? = nil
    for n in stride(from: subs.count, through: 0, by: -1) {
        var rel: [String: Any] = ["primaryCategory": ["data": ["type": "appCategories", "id": "GAMES"]]]
        if n > 0 { rel["primarySubcategoryOne"] = ["data": ["type": "appCategories", "id": subs[0]]] }
        if n > 1 { rel["primarySubcategoryTwo"] = ["data": ["type": "appCategories", "id": subs[1]]] }
        do { _ = try await call("PATCH", "/v1/appInfos/\(infoID)", ["data": ["type": "appInfos", "id": infoID, "relationships": rel]]); return }
        catch { last = error }
    }
    throw last ?? AppleError(description: "no category accepted")
}

/// prices VIP at $3.99 in the US and Apple's matching price in every other country (what the website's price screen does)
func priceVip(_ planID: String) async throws -> Int {
    var url: String? = "/v1/subscriptions/\(planID)/pricePoints?filter[territory]=USA&limit=200"
    var usa: String? = nil
    while let u = url, usa == nil {
        let j = try await call("GET", u)
        usa = (j["data"] as? [[String: Any]] ?? []).first { (attrs($0)["customerPrice"] as? String) == "3.99" }?["id"] as? String
        url = (j["links"] as? [String: Any])?["next"] as? String
    }
    guard let usa else { throw AppleError(description: "Apple has no $3.99 price point") }
    var points = [usa]
    url = "/v1/subscriptionPricePoints/\(usa)/equalizations?limit=200"
    while let u = url {
        let j = try await call("GET", u)
        points += (j["data"] as? [[String: Any]] ?? []).compactMap { $0["id"] as? String }
        url = (j["links"] as? [String: Any])?["next"] as? String
    }
    var done = 0
    for p in points {
        if (try? await call("POST", "/v1/subscriptionPrices", ["data": ["type": "subscriptionPrices", "attributes": ["preserveCurrentPrice": false],
            "relationships": ["subscription": ["data": ["type": "subscriptions", "id": planID]],
                              "subscriptionPricePoint": ["data": ["type": "subscriptionPricePoints", "id": p]]]]])) != nil { done += 1 }
    }
    return done
}

if env["MODE"] == "bundle" { // used by upload-app.sh: print the Mirror Drop app's bundle ID
    do {
        var apps = (try await call("GET", "/v1/apps?filter[bundleId]=\(bundleID)"))["data"] as? [[String: Any]] ?? []
        if apps.isEmpty { apps = ((try await call("GET", "/v1/apps?limit=200"))["data"] as? [[String: Any]] ?? []).filter { (attrs($0)["name"] as? String ?? "").lowercased().contains("mirror") } }
        if let b = attrs(apps.first)["bundleId"] as? String { print(b); exit(0) }
        FileHandle.standardError.write(Data("No Mirror Drop app found in App Store Connect for this key.\n".utf8)); exit(1)
    } catch { FileHandle.standardError.write(Data("\(error)\n".utf8)); exit(1) }
}
if env["MODE"] == "appid" { // used by upload-app.sh: the app's Apple ID, for the App Store link on the share card
    do {
        var apps = (try await call("GET", "/v1/apps?filter[bundleId]=\(bundleID)"))["data"] as? [[String: Any]] ?? []
        if apps.isEmpty { apps = ((try await call("GET", "/v1/apps?limit=200"))["data"] as? [[String: Any]] ?? []).filter { (attrs($0)["name"] as? String ?? "").lowercased().contains("mirror") } }
        if let id = apps.first?["id"] as? String { print(id); exit(0) }
        exit(1)
    } catch { FileHandle.standardError.write(Data("\(error)\n".utf8)); exit(1) }
}
if env["MODE"] == "testflight" { // used by testflight-app.sh: the owner's Apple ID can install every new build on their iPhone with TestFlight
    let email = (env["TESTER"] ?? "").trimmingCharacters(in: .whitespaces).lowercased()
    guard email.contains("@") else { print("✗ No email given."); exit(1) }
    do {
        var apps = (try await call("GET", "/v1/apps?filter[bundleId]=\(bundleID)"))["data"] as? [[String: Any]] ?? []
        if apps.isEmpty { apps = ((try await call("GET", "/v1/apps?limit=200"))["data"] as? [[String: Any]] ?? []).filter { (attrs($0)["name"] as? String ?? "").lowercased().contains("mirror") } }
        guard let app = apps.first, let appID = app["id"] as? String else { print("✗ No Mirror Drop app found."); exit(1) }
        // 1. an internal TestFlight group that gets every build automatically
        let groups = (try await call("GET", "/v1/apps/\(appID)/betaGroups?limit=50"))["data"] as? [[String: Any]] ?? []
        var gid = groups.first(where: { (attrs($0)["isInternalGroup"] as? Bool) == true && (attrs($0)["hasAccessToAllBuilds"] as? Bool) == true })?["id"] as? String
        if gid == nil {
            gid = dataOf(try await call("POST", "/v1/betaGroups", ["data": ["type": "betaGroups", "attributes": ["name": "Mirror Drop testers", "isInternalGroup": true, "hasAccessToAllBuilds": true],
                "relationships": ["app": ["data": ["type": "apps", "id": appID]]]]]))?["id"] as? String
            print("✓ TestFlight group made: Mirror Drop testers (gets every new build)")
        } else { print("✓ TestFlight group ready") }
        guard let group = gid else { print("✗ Couldn't make the TestFlight group."); exit(1) }
        // 2. the Apple ID in it (TestFlight's internal testers must be on the App Store Connect team: invite it first if needed)
        let users = (try await call("GET", "/v1/users?filter[username]=\(email)&limit=1"))["data"] as? [[String: Any]] ?? []
        if users.isEmpty {
            let invites = (try await call("GET", "/v1/userInvitations?filter[email]=\(email)&limit=1"))["data"] as? [[String: Any]] ?? []
            if invites.isEmpty {
                _ = try await call("POST", "/v1/userInvitations", ["data": ["type": "userInvitations", "attributes": ["email": email, "firstName": "Mirror Drop", "lastName": "Tester",
                    "roles": ["DEVELOPER"], "allAppsVisible": true, "provisioningAllowed": false]]])
                print("✓ Apple is emailing an invitation to \(email)")
            } else { print("· the invitation to \(email) is still waiting to be accepted") }
            print("\nOpen that email, tap Accept (it opens App Store Connect: sign in with that Apple ID), then run this line again.")
            exit(0)
        }
        do { _ = try await call("POST", "/v1/betaTesters", ["data": ["type": "betaTesters", "attributes": ["email": email, "firstName": "Mirror Drop", "lastName": "Tester"],
                "relationships": ["betaGroups": ["data": [["type": "betaGroups", "id": group]]]]]])
             print("✓ \(email) added to TestFlight")
        } catch { if "\(error)".contains("409") || "\(error)".lowercased().contains("already") { print("✓ \(email) is already a TestFlight tester") } else { throw error } }
        // 3. the newest build
        if let b = ((try await call("GET", "/v1/builds?filter[app]=\(appID)&sort=-uploadedDate&limit=1"))["data"] as? [[String: Any]])?.first {
            let st = attrs(b)["processingState"] as? String ?? "?"
            print("Newest build \(attrs(b)["version"] ?? ""): " + (st == "VALID" ? "ready in TestFlight" : st == "PROCESSING" ? "Apple is still processing it (10 to 30 minutes)" : st))
        } else { print("No build uploaded yet: run upload-app.sh first.") }
        print("\nOn your iPhone: install TestFlight from the App Store, sign in with \(email), open the invitation (or TestFlight itself) and tap Install.")
        print("Purchases in TestFlight are free test purchases: buy packs, continues and VIP as often as you like.")
        exit(0)
    } catch { print("✗ \(error)\nIf this mentions permissions, the API key needs the Admin role."); exit(1) }
}
if env["MODE"] == "status" { // used by status-app.sh: where the app and its purchases are in App Review, in plain words
    let plain: [String: String] = ["PREPARE_FOR_SUBMISSION": "not submitted yet", "READY_FOR_REVIEW": "ready, not submitted yet",
        "WAITING_FOR_REVIEW": "submitted: waiting for Apple (usually within 24 to 48 hours)", "IN_REVIEW": "Apple is reviewing it right now",
        "PENDING_DEVELOPER_RELEASE": "APPROVED: release it in App Store Connect (Distribution, Release This Version)",
        "PENDING_APPLE_RELEASE": "APPROVED: Apple is releasing it", "PROCESSING_FOR_APP_STORE": "APPROVED: going live on the App Store",
        "PROCESSING_FOR_DISTRIBUTION": "APPROVED: going live on the App Store",
        "READY_FOR_SALE": "LIVE on the App Store", "READY_FOR_DISTRIBUTION": "LIVE on the App Store", "ACCEPTED": "APPROVED",
        "REJECTED": "REJECTED: read Apple's message in App Store Connect, App Review", "METADATA_REJECTED": "REJECTED (page details only): read Apple's message in App Store Connect",
        "DEVELOPER_REJECTED": "pulled back by you: run the submit step again", "INVALID_BINARY": "the build was refused: upload a new one",
        "UNRESOLVED_ISSUES": "Apple sent a message to answer: App Store Connect, App Review", "COMPLETE": "review finished",
        "MISSING_METADATA": "missing details: finish it in App Store Connect", "READY_TO_SUBMIT": "ready, goes in with the next submission",
        "PENDING_BINARY_APPROVAL": "submitted with the app", "APPROVED": "approved", "DEVELOPER_ACTION_NEEDED": "Apple needs a change from you",
        "VALID": "processed and ready", "PROCESSING": "Apple is still processing it", "FAILED": "processing failed: upload again"]
    let say = { (s: String) -> String in plain[s].map { "\($0)  [\(s)]" } ?? s }
    do {
        var apps = (try await call("GET", "/v1/apps?filter[bundleId]=\(bundleID)"))["data"] as? [[String: Any]] ?? []
        if apps.isEmpty { apps = ((try await call("GET", "/v1/apps?limit=200"))["data"] as? [[String: Any]] ?? []).filter { (attrs($0)["name"] as? String ?? "").lowercased().contains("mirror") } }
        guard let app = apps.first, let appID = app["id"] as? String else { print("✗ No Mirror Drop app found."); exit(1) }
        print("\(attrs(app)["name"] ?? "Mirror Drop")  ·  apps.apple.com/app/id\(appID)\n")
        let versions = (try await call("GET", "/v1/apps/\(appID)/appStoreVersions?filter[platform]=IOS&limit=3"))["data"] as? [[String: Any]] ?? []
        for v in versions.prefix(1) {
            let a = attrs(v), state = a["appVersionState"] as? String ?? a["appStoreState"] as? String ?? "?"
            print("Version \(a["versionString"] ?? ""): \(say(state))")
            if let vid = v["id"] as? String, let b = dataOf((try? await call("GET", "/v1/appStoreVersions/\(vid)/build")) ?? [:]) {
                print("  build \(attrs(b)["version"] ?? ""): \(say(attrs(b)["processingState"] as? String ?? "?"))")
            } else { print("  no build attached yet (run the submit step)") }
        }
        let subs = (try await call("GET", "/v1/reviewSubmissions?filter[app]=\(appID)&filter[platform]=IOS&limit=3"))["data"] as? [[String: Any]] ?? []
        if let r = subs.first { print("Review submission: \(say(attrs(r)["state"] as? String ?? "?"))") }
        print("\nIn-app purchases:")
        for iap in (try await call("GET", "/v1/apps/\(appID)/inAppPurchasesV2?limit=200"))["data"] as? [[String: Any]] ?? [] {
            print("  \(attrs(iap)["productId"] as? String ?? "?"): \(say(attrs(iap)["state"] as? String ?? "?"))")
        }
        for group in (try await call("GET", "/v1/apps/\(appID)/subscriptionGroups?limit=50"))["data"] as? [[String: Any]] ?? [] {
            guard let gid = group["id"] as? String else { continue }
            for plan in (try await call("GET", "/v1/subscriptionGroups/\(gid)/subscriptions?limit=50"))["data"] as? [[String: Any]] ?? [] {
                print("  \(attrs(plan)["productId"] as? String ?? "?") (VIP): \(say(attrs(plan)["state"] as? String ?? "?"))")
            }
        }
        exit(0)
    } catch { print("✗ \(error)"); exit(1) }
}
if env["MODE"] == "rights" { // used by rights-app.sh: saves the owner's own Content Rights answer (ANSWER=yes|no)
    do {
        let value = env["ANSWER"] == "yes" ? "USES_THIRD_PARTY_CONTENT" : "DOES_NOT_USE_THIRD_PARTY_CONTENT"
        var apps = (try await call("GET", "/v1/apps?filter[bundleId]=\(bundleID)"))["data"] as? [[String: Any]] ?? []
        if apps.isEmpty { apps = ((try await call("GET", "/v1/apps?limit=200"))["data"] as? [[String: Any]] ?? []).filter { (attrs($0)["name"] as? String ?? "").lowercased().contains("mirror") } }
        guard let appID = apps.first?["id"] as? String else { print("✗ No Mirror Drop app found."); exit(1) }
        _ = try await call("PATCH", "/v1/apps/\(appID)", ["data": ["type": "apps", "id": appID, "attributes": ["contentRightsDeclaration": value]]])
        print("✓ Content Rights saved: \(env["ANSWER"] == "yes" ? "Yes, it contains third-party content" : "No third-party content")")
        exit(0)
    } catch { print("✗ \(error)"); exit(1) }
}

if env["MODE"] == "sign" { // used by upload-app.sh: App Store signing for the app, created with the API key (no device needed)
    let out = env["OUT"] ?? "."
    func save(_ name: String, _ b64: String) throws { try Data(base64Encoded: b64)!.write(to: URL(fileURLWithPath: out + "/" + name)) }
    do {
        // the app's ID, with Game Center switched on
        var bid = ((try await call("GET", "/v1/bundleIds?filter[identifier]=\(bundleID)&limit=20"))["data"] as? [[String: Any]] ?? [])
            .first { (attrs($0)["identifier"] as? String) == bundleID }?["id"] as? String
        if bid == nil {
            bid = dataOf(try await call("POST", "/v1/bundleIds", ["data": ["type": "bundleIds", "attributes": ["identifier": bundleID, "name": "Mirror Drop", "platform": "IOS"]]]))?["id"] as? String
            print("✓ registered the app ID \(bundleID)")
        }
        guard let bundleRes = bid else { print("✗ couldn't find or register the app ID"); exit(1) }
        let caps = (try await call("GET", "/v1/bundleIds/\(bundleRes)/bundleIdCapabilities"))["data"] as? [[String: Any]] ?? []
        if !caps.contains(where: { (attrs($0)["capabilityType"] as? String) == "GAME_CENTER" }) {
            _ = try? await call("POST", "/v1/bundleIdCapabilities", ["data": ["type": "bundleIdCapabilities", "attributes": ["capabilityType": "GAME_CENTER"],
                "relationships": ["bundleId": ["data": ["type": "bundleIds", "id": bundleRes]]]]])
            print("✓ Game Center switched on for the app ID")
        }
        // a distribution certificate made from this Mac's own key (the private key never leaves the Mac)
        var certID = (try? String(contentsOfFile: out + "/cert.id", encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !certID.isEmpty, (try? await call("GET", "/v1/certificates/\(certID)")) == nil { certID = "" }
        if certID.isEmpty {
            let csr = try String(contentsOfFile: out + "/dist.csr", encoding: .utf8)
            let cert = dataOf(try await call("POST", "/v1/certificates", ["data": ["type": "certificates", "attributes": ["certificateType": "DISTRIBUTION", "csrContent": csr]]]))!
            certID = cert["id"] as! String
            try save("dist.cer", attrs(cert)["certificateContent"] as! String)
            try certID.write(toFile: out + "/cert.id", atomically: true, encoding: .utf8)
            print("✓ created an Apple Distribution certificate")
        }
        // a fresh App Store profile for the app with that certificate
        let name = "Mirror Drop App Store \(Int(Date().timeIntervalSince1970))"
        let prof = dataOf(try await call("POST", "/v1/profiles", ["data": ["type": "profiles", "attributes": ["name": name, "profileType": "IOS_APP_STORE"],
            "relationships": ["bundleId": ["data": ["type": "bundleIds", "id": bundleRes]], "certificates": ["data": [["type": "certificates", "id": certID]]]]]]))!
        try save("app.mobileprovision", attrs(prof)["profileContent"] as! String)
        print("PROFILE_NAME=\(name)")
        print("PROFILE_UUID=\(attrs(prof)["uuid"] as? String ?? "")")
        exit(0)
    } catch { print("✗ \(error)"); exit(1) }
}
if env["MODE"] == "fill" { // used by fill-app.sh: everything on the 1.0 page that the API can set
    let siteBase = env["SITE"] ?? ""
    let privacyURL = siteBase + "/privacy.html", supportURL = siteBase + "/index.html"
    let desc = """
Two balls. One tap.

Mirror Drop is a calm-looking, fast-playing arcade game. Every tap moves both balls at once, mirrored across the screen. At the edge, they turn around. Thread them through the falling blocks, grab gems to build your combo, and every ten seconds the world speeds up.

SIXTEEN LIVING SKIES
The weather changes while you play, and every event looks and plays differently. Fly over a sea of clouds as golden hour fades to blue. Watch the moon slide across the sun until the diamond ring flashes at totality. Drift past Mt Fuji under falling cherry blossom, dodge lightning that charges the blocks, slide on the ice under a ring of light around the sun, and play beneath the northern lights, meteor showers and a violet dusk full of fireflies. The rarest events take weeks to find. And watch the skies for an alien invasion.

YOUR PACE
• Six difficulties, from Chill to Impossible
• Normal races to 1,000, Infinite never ends, and Zen is a calm run you can't lose
• A new Daily Challenge every day, with its own leaderboard, a calendar and streaks
• Two or three columns per side
• Game Center leaderboards for every difficulty
• Share your best with a beautiful score card

FAIR TO PLAY
Easy and Normal are free forever. Unlock more with a one-time pack, with no ads. Catch gems to earn Mirror Shards and spend them on continues. Supporters get the Golden Run: beat your best and the balls turn to liquid gold. Mirror Drop VIP, an optional subscription, adds free weekly continues, advanced tips and a weekly preview of a rare event.

PLAYS ANYWHERE
No Wi-Fi needed, no account, no tracking. Smooth on every iPhone, respects Reduce Motion, and pauses itself the moment you leave.

One tap to learn. One more run, every time.
MIRROR DROP VIP
An optional auto-renewing monthly subscription. Payment is charged to your Apple Account at confirmation of purchase. It renews automatically unless cancelled at least 24 hours before the end of the current period, and you can manage or cancel it any time in your Apple Account settings.
Terms of Use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: \(privacyURL)
"""
    func step(_ label: String, _ f: () async throws -> Void) async { do { try await f(); print("✓ \(label)") } catch { print("✗ \(label): \(error)") } }
    do {
        var apps = (try await call("GET", "/v1/apps?filter[bundleId]=\(bundleID)"))["data"] as? [[String: Any]] ?? []
        if apps.isEmpty { apps = ((try await call("GET", "/v1/apps?limit=200"))["data"] as? [[String: Any]] ?? []).filter { (attrs($0)["name"] as? String ?? "").lowercased().contains("mirror") } }
        guard let app = apps.first, let appID = app["id"] as? String else { print("✗ No Mirror Drop app found."); exit(1) }
        guard let ver = try await ensureVersion(appID), let verID = ver["id"] as? String else { print("✗ Couldn't open version \(appVersion)."); exit(1) }
        print("Version \(appVersion)")
        let infos = (try await call("GET", "/v1/apps/\(appID)/appInfos"))["data"] as? [[String: Any]] ?? []
        let info = infos.first(where: { ["PREPARE_FOR_SUBMISSION", "WAITING_FOR_REVIEW"].contains(attrs($0)["appStoreState"] as? String ?? attrs($0)["state"] as? String ?? "") }) ?? infos.first
        guard let infoID = info?["id"] as? String else { print("✗ No app information found."); exit(1) }

        await step("category: Games (Casual, Action)") { try await setCategory(infoID) }
        await step("privacy policy URL and subtitle") {
            let locs = (try await call("GET", "/v1/appInfos/\(infoID)/appInfoLocalizations"))["data"] as? [[String: Any]] ?? []
            guard let loc = locs.first(where: { (attrs($0)["locale"] as? String ?? "").hasPrefix("en") }) ?? locs.first, let lid = loc["id"] as? String else { throw AppleError(description: "no app info language") }
            _ = try await call("PATCH", "/v1/appInfoLocalizations/\(lid)", ["data": ["type": "appInfoLocalizations", "id": lid, "attributes": ["privacyPolicyUrl": privacyURL, "subtitle": "Two balls. One tap. Wild skies"]]])
        }
        var verLocID = ""
        await step("description, keywords, support and marketing URLs, promotional text") {
            let locs = (try await call("GET", "/v1/appStoreVersions/\(verID)/appStoreVersionLocalizations"))["data"] as? [[String: Any]] ?? []
            guard let loc = locs.first(where: { (attrs($0)["locale"] as? String ?? "").hasPrefix("en") }) ?? locs.first, let lid = loc["id"] as? String else { throw AppleError(description: "no version language") }
            verLocID = lid
            _ = try await call("PATCH", "/v1/appStoreVersionLocalizations/\(lid)", ["data": ["type": "appStoreVersionLocalizations", "id": lid, "attributes": [
                "description": desc, "keywords": "offline,arcade,reflex,dodge,one tap,casual,weather,aurora,storm,mirror,endless,daily,zen,balls",
                "supportUrl": supportURL, "marketingUrl": supportURL,
                "promotionalText": "Two balls, one tap, sixteen living skies: an eclipse, Mt Fuji in blossom, golden hour over the clouds, the northern lights. No ads, no tracking, plays fully offline."]]])
        }
        await step("What's New in \(appVersion)") { // an update needs its release notes (Apple refuses them on a first release, so this is its own step)
            for l in (try await call("GET", "/v1/appStoreVersions/\(verID)/appStoreVersionLocalizations"))["data"] as? [[String: Any]] ?? [] { guard let lid = l["id"] as? String else { continue }
                _ = try await call("PATCH", "/v1/appStoreVersionLocalizations/\(lid)", ["data": ["type": "appStoreVersionLocalizations", "id": lid, "attributes": ["whatsNew": whatsNew]]]) } }
        await step("copyright") {
            _ = try await call("PATCH", "/v1/appStoreVersions/\(verID)", ["data": ["type": "appStoreVersions", "id": verID, "attributes": ["copyright": "2026 " + (env["OWNER"] ?? "")]]])
        }
        await step("App Review contact and notes") {
            let names = (env["OWNER"] ?? "").split(separator: " ", maxSplits: 1).map(String.init)
            let a: [String: Any] = ["contactFirstName": names.first ?? "", "contactLastName": names.count > 1 ? names[1] : (names.first ?? ""),
                "contactPhone": env["PHONE"] ?? "", "contactEmail": env["EMAIL"] ?? "", "demoAccountRequired": false,
                "notes": "Mirror Drop is free: Easy and Normal are always playable, with no account and no internet connection needed.\n\nIn-app purchases (all reachable from the menu without playing far):\n1. One-time packs (non-consumable): Plus, Pro, Max, Supporter, and upgrades priced at the difference. Tap a locked difficulty on the slider, a locked mode (Infinite, Zen) or the Daily Challenge button to open the Unlock screen. Restore Purchases is at the bottom of that screen.\n2. Continues (consumable: 1, 2, 5, 10 or 20): tap the round profile picture on the menu, then Purchase Continues. Each pack has Buy (spends Mirror Shards earned by catching gems in play) and a price button (App Store purchase). Owned continues appear as a Continue button on the crash screen. Restore Purchases is on this screen too.\n3. Mirror Drop VIP (auto-renewable monthly subscription): on the Purchase Continues screen, tap Buy VIP. The VIP screen shows the price and renewal terms, Restore Purchases, Manage Subscription, and links to the Terms of Use (Apple standard EULA) and the Privacy Policy.\n\nGame Center sign-in is optional and used only for leaderboards. The share button on the crash screen and in the profile opens a share screen with a score card image: Send to Contacts (Messages), Copy Image, Save Image (add-only Photos permission) and More (the system share sheet)."]
            if let d = dataOf((try? await call("GET", "/v1/appStoreVersions/\(verID)/appStoreReviewDetail")) ?? [:]), let did = d["id"] as? String {
                _ = try await call("PATCH", "/v1/appStoreReviewDetails/\(did)", ["data": ["type": "appStoreReviewDetails", "id": did, "attributes": a]])
            } else {
                _ = try await call("POST", "/v1/appStoreReviewDetails", ["data": ["type": "appStoreReviewDetails", "attributes": a,
                    "relationships": ["appStoreVersion": ["data": ["type": "appStoreVersions", "id": verID]]]]])
            }
        }
        await step("age rating: none of the content questions apply (4+)") {
            var d = dataOf((try? await call("GET", "/v1/appInfos/\(infoID)/ageRatingDeclaration")) ?? [:])
            if d == nil { d = dataOf(try await call("GET", "/v1/appStoreVersions/\(verID)/ageRatingDeclaration")) }
            guard let aid = d?["id"] as? String else { throw AppleError(description: "no age rating found") }
            let keys = ["alcoholTobaccoOrDrugUseOrReferences", "sexualContentOrNudity", "profanityOrCrudeHumor", "advertising", "gamblingSimulated", "contests",
                        "violenceCartoonOrFantasy", "messagingAndChat", "gambling", "sexualContentGraphicAndNudity", "healthOrWellnessTopics", "gunsOrOtherWeapons",
                        "violenceRealisticProlongedGraphicOrSadistic", "horrorOrFearThemes", "matureOrSuggestiveThemes", "socialMedia", "medicalOrTreatmentInformation",
                        "userGeneratedContent", "lootBox", "ageAssurance", "parentalControls", "unrestrictedWebAccess", "violenceRealistic"]
            var bad: [String] = []
            for k in keys { // each is either a level ("NONE") or a yes/no question (false), depending on the question
                let body: (Any) -> [String: Any] = { v in ["data": ["type": "ageRatingDeclarations", "id": aid, "attributes": [k: v]]] }
                if (try? await call("PATCH", "/v1/ageRatingDeclarations/\(aid)", body("NONE"))) == nil, (try? await call("PATCH", "/v1/ageRatingDeclarations/\(aid)", body(false))) == nil { bad.append(k) }
            }
            if !bad.isEmpty { throw AppleError(description: "couldn't answer: " + bad.joined(separator: ", ")) }
        }
        await step("\(shots.count) App Store screenshots (iPhone 6.9\")") {
            guard !verLocID.isEmpty else { throw AppleError(description: "no version language") }
            let sets = (try await call("GET", "/v1/appStoreVersionLocalizations/\(verLocID)/appScreenshotSets"))["data"] as? [[String: Any]] ?? []
            var setID = sets.first(where: { (attrs($0)["screenshotDisplayType"] as? String) == "APP_IPHONE_67" })?["id"] as? String
            if let sid = setID {
                let have = (try await call("GET", "/v1/appScreenshotSets/\(sid)/appScreenshots"))["data"] as? [[String: Any]] ?? []
                let mine = try shots.map { f in Insecure.MD5.hash(data: try Data(contentsOf: URL(fileURLWithPath: f))).map { String(format: "%02x", $0) }.joined() }
                if have.map({ attrs($0)["sourceFileChecksum"] as? String ?? "" }) == mine { print("   already up to date"); return } // exactly these, in this order
                for h in have { _ = try? await call("DELETE", "/v1/appScreenshots/\(h["id"] as! String)") }                                 // anything else is replaced
            } else {
                setID = dataOf(try await call("POST", "/v1/appScreenshotSets", ["data": ["type": "appScreenshotSets", "attributes": ["screenshotDisplayType": "APP_IPHONE_67"],
                    "relationships": ["appStoreVersionLocalization": ["data": ["type": "appStoreVersionLocalizations", "id": verLocID]]]]]))?["id"] as? String
            }
            guard let sid = setID else { throw AppleError(description: "couldn't make a screenshot set") }
            for file in shots {
                let bytes = try Data(contentsOf: URL(fileURLWithPath: file))
                let res = dataOf(try await call("POST", "/v1/appScreenshots", ["data": ["type": "appScreenshots",
                    "attributes": ["fileName": (file as NSString).lastPathComponent, "fileSize": bytes.count],
                    "relationships": ["appScreenshotSet": ["data": ["type": "appScreenshotSets", "id": sid]]]]]))!
                for op in attrs(res)["uploadOperations"] as? [[String: Any]] ?? [] {
                    let off = op["offset"] as? Int ?? 0, len = op["length"] as? Int ?? bytes.count
                    var r = URLRequest(url: URL(string: op["url"] as! String)!); r.httpMethod = op["method"] as? String ?? "PUT"
                    for h in op["requestHeaders"] as? [[String: String]] ?? [] { r.setValue(h["value"], forHTTPHeaderField: h["name"] ?? "") }
                    _ = try await URLSession.shared.upload(for: r, from: bytes.subdata(in: off..<min(off + len, bytes.count)))
                }
                let md5 = Insecure.MD5.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
                _ = try await call("PATCH", "/v1/appScreenshots/\(res["id"] as! String)", ["data": ["type": "appScreenshots", "id": res["id"] as! String,
                    "attributes": ["uploaded": true, "sourceFileChecksum": md5]]])
                print("   uploaded \((file as NSString).lastPathComponent)")
            }
        }
        if !ipadShots.isEmpty {
        await step("\(ipadShots.count) App Store screenipadShots (iPad 13\")") {
            guard !verLocID.isEmpty else { throw AppleError(description: "no version language") }
            let sets = (try await call("GET", "/v1/appStoreVersionLocalizations/\(verLocID)/appScreenshotSets"))["data"] as? [[String: Any]] ?? []
            var setID = sets.first(where: { (attrs($0)["screenshotDisplayType"] as? String) == "APP_IPAD_PRO_3GEN_129" })?["id"] as? String
            if let sid = setID {
                let have = (try await call("GET", "/v1/appScreenshotSets/\(sid)/appScreenipadShots"))["data"] as? [[String: Any]] ?? []
                let mine = try ipadShots.map { f in Insecure.MD5.hash(data: try Data(contentsOf: URL(fileURLWithPath: f))).map { String(format: "%02x", $0) }.joined() }
                if have.map({ attrs($0)["sourceFileChecksum"] as? String ?? "" }) == mine { print("   already up to date"); return } // exactly these, in this order
                for h in have { _ = try? await call("DELETE", "/v1/appScreenipadShots/\(h["id"] as! String)") }                                 // anything else is replaced
            } else {
                setID = dataOf(try await call("POST", "/v1/appScreenshotSets", ["data": ["type": "appScreenshotSets", "attributes": ["screenshotDisplayType": "APP_IPAD_PRO_3GEN_129"],
                    "relationships": ["appStoreVersionLocalization": ["data": ["type": "appStoreVersionLocalizations", "id": verLocID]]]]]))?["id"] as? String
            }
            guard let sid = setID else { throw AppleError(description: "couldn't make a screenshot set") }
            for file in ipadShots {
                let bytes = try Data(contentsOf: URL(fileURLWithPath: file))
                let res = dataOf(try await call("POST", "/v1/appScreenipadShots", ["data": ["type": "appScreenipadShots",
                    "attributes": ["fileName": (file as NSString).lastPathComponent, "fileSize": bytes.count],
                    "relationships": ["appScreenshotSet": ["data": ["type": "appScreenshotSets", "id": sid]]]]]))!
                for op in attrs(res)["uploadOperations"] as? [[String: Any]] ?? [] {
                    let off = op["offset"] as? Int ?? 0, len = op["length"] as? Int ?? bytes.count
                    var r = URLRequest(url: URL(string: op["url"] as! String)!); r.httpMethod = op["method"] as? String ?? "PUT"
                    for h in op["requestHeaders"] as? [[String: String]] ?? [] { r.setValue(h["value"], forHTTPHeaderField: h["name"] ?? "") }
                    _ = try await URLSession.shared.upload(for: r, from: bytes.subdata(in: off..<min(off + len, bytes.count)))
                }
                let md5 = Insecure.MD5.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
                _ = try await call("PATCH", "/v1/appScreenipadShots/\(res["id"] as! String)", ["data": ["type": "appScreenipadShots", "id": res["id"] as! String,
                    "attributes": ["uploaded": true, "sourceFileChecksum": md5]]])
                print("   uploaded \((file as NSString).lastPathComponent)")
            }
        }
        }
        await step("Game Center for this version") {
            var gcd = dataOf((try? await call("GET", "/v1/apps/\(appID)/gameCenterDetail")) ?? [:])?["id"] as? String
            if gcd == nil {
                gcd = dataOf(try await call("POST", "/v1/gameCenterDetails", ["data": ["type": "gameCenterDetails",
                    "relationships": ["app": ["data": ["type": "apps", "id": appID]]]]]))?["id"] as? String
            }
            do { _ = try await call("POST", "/v1/gameCenterAppVersions", ["data": ["type": "gameCenterAppVersions",
                    "relationships": ["appStoreVersion": ["data": ["type": "appStoreVersions", "id": verID]]]]])
            } catch { if !"\(error)".contains("409") { throw error } }
            guard let detail = gcd else { return }
            let boards: [(String, String)] = [("mirrordrop.chill", "Chill"), ("mirrordrop.easy", "Easy"), ("mirrordrop.normal", "Normal"), ("mirrordrop.hard", "Hard"),
                ("mirrordrop.insane", "Insane"), ("mirrordrop.impossible", "Impossible"), ("mirrordrop.infinite.chill", "Chill · Infinite"),
                ("mirrordrop.infinite.easy", "Easy · Infinite"), ("mirrordrop.infinite.normal", "Normal · Infinite"), ("mirrordrop.infinite.hard", "Hard · Infinite"),
                ("mirrordrop.infinite.insane", "Insane · Infinite"), ("mirrordrop.infinite.impossible", "Impossible · Infinite"), ("mirrordrop.daily", "Daily Challenge")]
            let existing = Set(((try? await call("GET", "/v1/gameCenterDetails/\(detail)/gameCenterLeaderboards?limit=200"))?["data"] as? [[String: Any]] ?? []).compactMap { attrs($0)["vendorIdentifier"] as? String })
            for (vid, name) in boards where !existing.contains(vid) {
                do {
                    let lb = dataOf(try await call("POST", "/v1/gameCenterLeaderboards", ["data": ["type": "gameCenterLeaderboards",
                        "attributes": ["referenceName": name, "vendorIdentifier": vid, "defaultFormatter": "INTEGER", "submissionType": "BEST_SCORE", "scoreSortType": "DESC",
                                       "scoreRangeStart": "0", "scoreRangeEnd": "1000000"],
                        "relationships": ["gameCenterDetail": ["data": ["type": "gameCenterDetails", "id": detail]]]]]))!
                    _ = try? await call("POST", "/v1/gameCenterLeaderboardLocalizations", ["data": ["type": "gameCenterLeaderboardLocalizations",
                        "attributes": ["locale": "en-US", "name": name], "relationships": ["gameCenterLeaderboard": ["data": ["type": "gameCenterLeaderboards", "id": lb["id"] as! String]]]]])
                    print("   leaderboard \(name)")
                } catch { print("   (leaderboard \(name) not added: \(error))") }
            }
        }
        print("\nLeft for you on the website (Apple has no API for these two):")
        print("  1. App Privacy → Get Started → \"No, we do not collect data from this app\" → Save → Publish")
        print("  2. App Information → Content Rights → answer the question about third-party content")
        exit(0)
    } catch { print("✗ \(error)"); exit(1) }
}
if env["MODE"] == "submit" { // used by submit-app.sh: build on 1.0, packs into the review, version submitted
    do {
        var apps = (try await call("GET", "/v1/apps?filter[bundleId]=\(bundleID)"))["data"] as? [[String: Any]] ?? []
        if apps.isEmpty { apps = ((try await call("GET", "/v1/apps?limit=200"))["data"] as? [[String: Any]] ?? []).filter { (attrs($0)["name"] as? String ?? "").lowercased().contains("mirror") } }
        guard let app = apps.first, let appID = app["id"] as? String else { print("✗ No Mirror Drop app found."); exit(1) }
        print("App: \(attrs(app)["name"] ?? "")")
        // the version waiting to be submitted
        guard let ver = try await ensureVersion(appID), let verID = ver["id"] as? String else { print("✗ Couldn't open version \(appVersion)."); exit(1) }
        print("Version \(attrs(ver)["versionString"] ?? "") (\(attrs(ver)["appStoreState"] ?? attrs(ver)["appVersionState"] ?? ""))")
        // the newest upload onto the version. WANT_BUILD is the build upload-app.sh just sent: Apple takes a few minutes to
        // even list a new upload, so wait until it shows up and is processed, never attaching the older build meanwhile
        let want = (env["WANT_BUILD"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        var newest: [String: Any]? = nil
        var said = ""
        for _ in 0..<120 { // up to an hour
            let builds = (try await call("GET", "/v1/builds?filter[app]=\(appID)&sort=-uploadedDate&limit=50"))["data"] as? [[String: Any]] ?? []
            let listed = want.isEmpty || builds.contains { (attrs($0)["version"] as? String) == want }
            newest = listed ? builds.first : nil
            if listed && (attrs(newest)["processingState"] as? String ?? "") != "PROCESSING" { break }
            let line = listed ? "Apple is processing build \(attrs(newest)["version"] ?? "") (usually 5 to 30 minutes). Waiting for it…"
                              : "Waiting for Apple to receive build \(want), the one just uploaded (usually a few minutes)…"
            if line != said { print(line); said = line }
            try await Task.sleep(nanoseconds: 30_000_000_000)
        }
        let bstate = attrs(newest)["processingState"] as? String ?? ""
        guard let build = newest, let buildID = build["id"] as? String, bstate == "VALID" else {
            if newest == nil { print("✗ Apple hasn't received build \(want) yet. If Apple emailed you about a problem with it, upload again; otherwise run this again in a few minutes.") }
            else if bstate == "PROCESSING" { print("✗ Apple is still processing build \(attrs(newest)["version"] ?? ""). Run this again in a few minutes.") }
            else { print("✗ Apple couldn't process build \(attrs(newest)["version"] ?? "") (\(bstate)). Upload a new one, then run this again:\n  curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/upload-app.sh | bash") }
            exit(1)
        }
        _ = try await call("PATCH", "/v1/appStoreVersions/\(verID)/relationships/build", ["data": ["type": "builds", "id": buildID]])
        print("✓ build \(attrs(build)["version"] ?? "") attached")
        // released automatically the moment Apple approves it (nothing to remember afterwards)
        if (try? await call("PATCH", "/v1/appStoreVersions/\(verID)", ["data": ["type": "appStoreVersions", "id": verID, "attributes": ["releaseType": "AFTER_APPROVAL"]]])) != nil { print("✓ goes live automatically once approved") }
        // the category Apple requires (Games: Casual, Action), set here too so a missing one never blocks the submission
        let infos = (try await call("GET", "/v1/apps/\(appID)/appInfos"))["data"] as? [[String: Any]] ?? []
        let editableInfo = ["PREPARE_FOR_SUBMISSION", "READY_FOR_REVIEW", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED"]
        if let info = infos.first(where: { editableInfo.contains(attrs($0)["state"] as? String ?? attrs($0)["appStoreState"] as? String ?? "") }) ?? infos.first, let infoID = info["id"] as? String {
            do { try await setCategory(infoID); print("✓ category: Games (Casual, Action)") } catch { print("✗ category: \(error)") }
        }
        // every pack that is ready goes into the review together with the version
        let iaps = (try await call("GET", "/v1/apps/\(appID)/inAppPurchasesV2?limit=200"))["data"] as? [[String: Any]] ?? []
        // 1. the review submission (reuse an open draft), with version 1.0 in it: Apple only takes first packs alongside a version
        let drafts = (try await call("GET", "/v1/reviewSubmissions?filter[app]=\(appID)&filter[platform]=IOS&filter[state]=READY_FOR_REVIEW"))["data"] as? [[String: Any]] ?? []
        var subID = drafts.first?["id"] as? String
        if subID == nil {
            subID = dataOf(try await call("POST", "/v1/reviewSubmissions", ["data": ["type": "reviewSubmissions", "attributes": ["platform": "IOS"],
                "relationships": ["app": ["data": ["type": "apps", "id": appID]]]]]))?["id"] as? String
        }
        guard let sub = subID else { print("✗ Couldn't start a review submission."); exit(1) }
        do { _ = try await call("POST", "/v1/reviewSubmissionItems", ["data": ["type": "reviewSubmissionItems", "relationships": [
                "reviewSubmission": ["data": ["type": "reviewSubmissions", "id": sub]], "appStoreVersion": ["data": ["type": "appStoreVersions", "id": verID]]]]])
             print("✓ version \(appVersion) added to the review")
        } catch {
            if !"\(error)".contains("already") {
                print("\n✗ Version \(appVersion) isn't ready to submit yet. What's missing, from Apple:\n\(error)")
                let said = "\(error)".lowercased()
                if said.contains("data usage") {
                    print("\nApp Privacy isn't published yet (Apple has no API for it, so it's done on the website, once):")
                    print("  appstoreconnect.apple.com → Apps → \(attrs(app)["name"] ?? "Mirror Drop") → App Privacy (left side) → Get Started")
                    print("  → \"No, we do not collect data from this app\" → Save → Publish (top right)")
                }
                if said.contains("primarycategory") { print("\nThe category was just set above; running this again picks it up.") }
                print("\nThen run this line again. Nothing was submitted."); exit(1)
            }
        }
        // 2. what goes in with it: every pack and Mirror Drop VIP (Apple reviews a first subscription only together with an
        //    app version; without VIP the reviewer couldn't buy it, and a purchase that doesn't work is a rejection).
        //    Everything is checked before anything is sent, so a purchase that isn't ready never leaves a half-sent review.
        var plans: [[String: Any]] = []
        for group in (try await call("GET", "/v1/apps/\(appID)/subscriptionGroups?limit=50"))["data"] as? [[String: Any]] ?? [] {
            guard let gid = group["id"] as? String else { continue }
            plans += (try await call("GET", "/v1/subscriptionGroups/\(gid)/subscriptions?limit=50"))["data"] as? [[String: Any]] ?? []
        }
        let inReview = ["WAITING_FOR_REVIEW", "IN_REVIEW", "PENDING_BINARY_APPROVAL", "APPROVED"]
        var notReady: [String] = []
        for iap in iaps {
            let pid = attrs(iap)["productId"] as? String ?? "", state = attrs(iap)["state"] as? String ?? ""
            if inReview.contains(state) { print("✓ \(pid) already in review (\(state))") }
            else if state != "READY_TO_SUBMIT" { print("✗ \(pid) is \(state): its price, display name or review screenshot is missing in App Store Connect"); notReady.append(pid) }
        }
        for plan in plans {
            let pid = attrs(plan)["productId"] as? String ?? "VIP", state = attrs(plan)["state"] as? String ?? ""
            if inReview.contains(state) { print("✓ \(pid) (VIP) already in review (\(state))") }
            else if state != "READY_TO_SUBMIT" { print("✗ \(pid) (VIP) is \(state): finish it in App Store Connect (price, display name and review screenshot; see appstore/VIP_SETUP.md)"); notReady.append(pid) }
        }
        if plans.isEmpty {
            print("✗ Mirror Drop VIP isn't in App Store Connect yet. The game offers it, so Apple's reviewer would find a button that can't buy anything.")
            print("  Create it (appstore/VIP_SETUP.md): the app → Subscriptions → group \"Mirror Drop VIP\" → mirrordrop.vip.monthly, 1 month, $3.99.")
            notReady.append("VIP")
        }
        if !notReady.isEmpty && env["FORCE"] != "1" {
            print("\nNot submitting yet: \(notReady.count) purchase(s) aren't ready (above). Fix them, then run this again. Nothing was submitted.")
            print("To submit the app without them anyway, run it with FORCE=1."); exit(1)
        }
        // 3. each one that's ready goes into the review
        var failed = 0
        func added(_ pid: String, _ error: Error) { // a purchase added on an earlier run counts as added
            if "\(error)".lowercased().contains("already") { print("✓ \(pid) already added") } else { print("✗ \(pid): \(error)"); failed += 1 }
        }
        for iap in iaps where (attrs(iap)["state"] as? String) == "READY_TO_SUBMIT" {
            guard let iid = iap["id"] as? String else { continue }
            let pid = attrs(iap)["productId"] as? String ?? iid
            do { _ = try await call("POST", "/v1/inAppPurchaseSubmissions", ["data": ["type": "inAppPurchaseSubmissions",
                    "relationships": ["inAppPurchaseV2": ["data": ["type": "inAppPurchases", "id": iid]]]]])
                 print("✓ \(pid) added to the review")
            } catch { added(pid, error) }
        }
        for plan in plans where (attrs(plan)["state"] as? String) == "READY_TO_SUBMIT" {
            guard let planID = plan["id"] as? String else { continue }
            let pid = attrs(plan)["productId"] as? String ?? planID
            do { _ = try await call("POST", "/v1/subscriptionSubmissions", ["data": ["type": "subscriptionSubmissions",
                    "relationships": ["subscription": ["data": ["type": "subscriptions", "id": planID]]]]])
                 print("✓ \(pid) (VIP) added to the review")
            } catch { added(pid + " (VIP)", error) }
        }
        if failed > 0 && env["FORCE"] != "1" {
            print("\nNot submitting yet: Apple refused \(failed) purchase(s) (above). Run this again; the ones already added stay added.")
            print("To submit the app without them anyway, run it with FORCE=1."); exit(1)
        }
        // 4. send it
        _ = try await call("PATCH", "/v1/reviewSubmissions/\(sub)", ["data": ["type": "reviewSubmissions", "id": sub, "attributes": ["submitted": true]]])
        print("\n✅ Submitted to App Review. Apple usually replies within 1–2 days (watch your email and App Store Connect).")
        exit(0)
    } catch {
        print("\n✗ Apple didn't accept the submission:\n\(error)")
        print("\nThat usually names a field that's still empty on the version page. Fill it in, then run this again."); exit(1)
    }
}
print("Connecting to App Store Connect…")
do {
    var apps = (try await call("GET", "/v1/apps?filter[bundleId]=\(bundleID)"))["data"] as? [[String: Any]] ?? []
    if apps.isEmpty { // a different bundle ID: take the app called Mirror Drop
        apps = ((try await call("GET", "/v1/apps?limit=200"))["data"] as? [[String: Any]] ?? []).filter { (attrs($0)["name"] as? String ?? "").lowercased().contains("mirror") }
    }
    guard let app = apps.first, let appID = app["id"] as? String else { print("✗ No Mirror Drop app found in App Store Connect for this key."); exit(1) }
    print("App: \(attrs(app)["name"] ?? "") (\(attrs(app)["bundleId"] ?? ""))\n")
    let iaps = (try await call("GET", "/v1/apps/\(appID)/inAppPurchasesV2?limit=200"))["data"] as? [[String: Any]] ?? []
    if iaps.isEmpty { print("No in-app purchases found yet.") }
    var fixed = 0
    for iap in iaps {
        let id = iap["id"] as! String, pid = attrs(iap)["productId"] as? String ?? id
        print("• \(pid)")
        let have = dataOf((try? await call("GET", "/v2/inAppPurchases/\(id)/appStoreReviewScreenshot")) ?? [:])
        if let have, let sid = have["id"] as? String {
            let state = (attrs(have)["assetDeliveryState"] as? [String: Any])?["state"] as? String ?? "unknown"
            if state == "COMPLETE" { print("   ✓ already has a good review screenshot"); fixed += 1; continue }
            _ = try? await call("DELETE", "/v1/inAppPurchaseAppStoreReviewScreenshots/\(sid)")
            print("   removed the stuck screenshot (it was \(state))")
        }
        var done = false
        for file in shots {
            let size = ((file as NSString).lastPathComponent as NSString).deletingPathExtension.components(separatedBy: "-").last ?? ""
            do {
                let r = try await upload(file, to: id)
                if r.ok { print("   ✓ review screenshot saved (\(size))"); done = true; fixed += 1; break }
                print("   ✗ \(size) refused: \(r.why)")
            } catch { print("   ✗ \(size) refused: \(error)") }
        }
        if !done { print("   ✗ no size was accepted for this pack (reasons above)") }
    }
    print("\n\(fixed) of \(iaps.count) packs have their review screenshot.")
    // Mirror Drop VIP: Apple takes a first subscription only with its review screenshot (the game's VIP screen) and a display
    // name for it and its group; whichever is missing is added here. Its price is set in App Store Connect (checked below).
    let vipShots = (env["VIPSHOTS"] ?? "").split(separator: "|").map(String.init)
    let groups = (try await call("GET", "/v1/apps/\(appID)/subscriptionGroups?limit=50"))["data"] as? [[String: Any]] ?? []
    if groups.isEmpty { print("\nMirror Drop VIP isn't in App Store Connect yet: create it as appstore/VIP_SETUP.md says, then run this again.") }
    for group in groups {
        guard let gid = group["id"] as? String else { continue }
        let gloc = (try? await call("GET", "/v1/subscriptionGroups/\(gid)/subscriptionGroupLocalizations?limit=50"))?["data"] as? [[String: Any]] ?? []
        if gloc.isEmpty {
            do { _ = try await call("POST", "/v1/subscriptionGroupLocalizations", ["data": ["type": "subscriptionGroupLocalizations",
                    "attributes": ["name": "Mirror Drop VIP", "locale": "en-US"],
                    "relationships": ["subscriptionGroup": ["data": ["type": "subscriptionGroups", "id": gid]]]]])
                 print("\n• VIP group: ✓ display name added") } catch { print("\n• VIP group: ✗ display name: \(error)") }
        }
        for plan in (try await call("GET", "/v1/subscriptionGroups/\(gid)/subscriptions?limit=50"))["data"] as? [[String: Any]] ?? [] {
            guard let planID = plan["id"] as? String else { continue }
            print("\n• \(attrs(plan)["productId"] as? String ?? planID) (VIP)")
            let loc = (try? await call("GET", "/v1/subscriptions/\(planID)/subscriptionLocalizations?limit=50"))?["data"] as? [[String: Any]] ?? []
            if loc.isEmpty {
                do { _ = try await call("POST", "/v1/subscriptionLocalizations", ["data": ["type": "subscriptionLocalizations",
                        "attributes": ["name": "Mirror Drop VIP", "locale": "en-US", "description": "Weekly free continues, tips and rare event previews."],
                        "relationships": ["subscription": ["data": ["type": "subscriptions", "id": planID]]]]])
                     print("   ✓ display name and description added") } catch { print("   ✗ display name: \(error)") }
            }
            var good = false
            if let have = dataOf((try? await call("GET", "/v1/subscriptions/\(planID)/appStoreReviewScreenshot")) ?? [:]), let sid = have["id"] as? String {
                let state = (attrs(have)["assetDeliveryState"] as? [String: Any])?["state"] as? String ?? "unknown"
                if state == "COMPLETE" { print("   ✓ already has a good review screenshot"); good = true }
                else { _ = try? await call("DELETE", "/v1/subscriptionAppStoreReviewScreenshots/\(sid)"); print("   removed the stuck screenshot (it was \(state))") }
            }
            if !good {
                for file in vipShots {
                    let size = ((file as NSString).lastPathComponent as NSString).deletingPathExtension.components(separatedBy: "-").last ?? ""
                    do {
                        let r = try await upload(file, to: planID, sub: true)
                        if r.ok { print("   ✓ review screenshot saved (the VIP screen, \(size))"); good = true; break }
                        print("   ✗ \(size) refused: \(r.why)")
                    } catch { print("   ✗ \(size) refused: \(error)") }
                }
                if !good { print("   ✗ no review screenshot was accepted (reasons above)") }
            }
            let prices = (try? await call("GET", "/v1/subscriptions/\(planID)/prices?limit=1"))?["data"] as? [[String: Any]] ?? []
            if prices.isEmpty {
                print("   setting the price: $3.99 in the US, Apple's matching price everywhere else (about a minute)…")
                do { let n = try await priceVip(planID); print(n > 0 ? "   ✓ priced in \(n) countries" : "   ✗ Apple refused every price") }
                catch { print("   ✗ price: \(error)") }
            }
            let now = attrs(dataOf((try? await call("GET", "/v1/subscriptions/\(planID)")) ?? [:]))["state"] as? String ?? "?"
            print("   " + (now == "READY_TO_SUBMIT" ? "✓ ready to submit" : now == "MISSING_METADATA" ? "still missing something (above); Apple can take a minute to update" : "state: \(now)"))
        }
    }
} catch {
    print("✗ \(error)")
    print("If this mentions authentication: check the Issuer ID, and that the key's access is Admin or App Manager.")
    exit(1)
}
