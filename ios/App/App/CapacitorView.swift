import SwiftUI
import UIKit
import GameKit
import Capacitor

public struct CapacitorView: UIViewControllerRepresentable {
    public func makeUIViewController(context: Context) -> CAPBridgeViewController {
        GameViewController()
    }

    public func updateUIViewController(_ vc: CAPBridgeViewController, context: Context) {}
}

/// The game's web view, with Apple's Game Center added to it.
class GameViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(GameCenterPlugin())
    }
}

/// Lets the game sign in to Game Center, send scores, read the world top 10 and open Apple's ranking screen.
@objc(GameCenterPlugin)
public class GameCenterPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "GameCenterPlugin"
    public let jsName = "GameCenter"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "signIn", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "submit", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "top", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "show", returnType: CAPPluginReturnPromise)
    ]
    private var started = false
    private var waiting: CAPPluginCall?

    @objc public func signIn(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            if self.started {
                call.resolve(["signedIn": GKLocalPlayer.local.isAuthenticated])
                return
            }
            self.started = true
            self.waiting = call
            GKLocalPlayer.local.authenticateHandler = { [weak self] signInScreen, _ in
                guard let self = self else { return }
                GKAccessPoint.shared.isActive = false
                if let signInScreen = signInScreen {
                    self.bridge?.viewController?.present(signInScreen, animated: true)
                    return
                }
                self.waiting?.resolve(["signedIn": GKLocalPlayer.local.isAuthenticated])
                self.waiting = nil
            }
        }
    }

    @objc public func submit(_ call: CAPPluginCall) {
        guard let id = call.getString("id"), let score = call.getInt("score") else {
            call.reject("A ranking id and a score are needed.")
            return
        }
        DispatchQueue.main.async {
            guard GKLocalPlayer.local.isAuthenticated else {
                call.reject("Not signed in to Game Center.")
                return
            }
            GKLeaderboard.submitScore(score, context: 0, player: GKLocalPlayer.local, leaderboardIDs: [id]) { error in
                if let error = error {
                    call.reject(error.localizedDescription)
                } else {
                    call.resolve()
                }
            }
        }
    }

    /// The ten best scores in the world, plus this player's own place.
    @objc public func top(_ call: CAPPluginCall) {
        guard let id = call.getString("id") else {
            call.reject("A ranking id is needed.")
            return
        }
        DispatchQueue.main.async {
            guard GKLocalPlayer.local.isAuthenticated else {
                call.reject("Not signed in to Game Center.", "SIGNIN")
                return
            }
            GKLeaderboard.loadLeaderboards(IDs: [id]) { boards, error in
                guard let board = boards?.first else {
                    call.reject(error?.localizedDescription ?? "This ranking was not found.")
                    return
                }
                board.loadEntries(for: .global, timeScope: .allTime, range: NSRange(location: 1, length: 10)) { mine, entries, _, error in
                    if let error = error {
                        call.reject(error.localizedDescription)
                        return
                    }
                    let me = GKLocalPlayer.local.gamePlayerID
                    func row(_ entry: GKLeaderboard.Entry) -> [String: Any] {
                        let isMe = entry.player.gamePlayerID == me
                        return [
                            "rank": entry.rank,
                            "name": isMe ? GKLocalPlayer.local.alias : entry.player.displayName,
                            "score": entry.score,
                            "me": isMe
                        ]
                    }
                    var result: [String: Any] = ["entries": (entries ?? []).map(row)]
                    if let mine = mine {
                        result["mine"] = row(mine)
                    }
                    call.resolve(result)
                }
            }
        }
    }

    @objc public func show(_ call: CAPPluginCall) {
        guard let id = call.getString("id") else {
            call.reject("A ranking id is needed.")
            return
        }
        DispatchQueue.main.async {
            guard GKLocalPlayer.local.isAuthenticated, let screen = self.bridge?.viewController else {
                call.reject("Not signed in to Game Center.")
                return
            }
            if #available(iOS 18.0, *) {
                GKAccessPoint.shared.parentWindow = screen.view.window
                GKAccessPoint.shared.trigger(leaderboardID: id, playerScope: .global, timeScope: .allTime, handler: {})
            } else {
                let ranking = GKGameCenterViewController(leaderboardID: id, playerScope: .global, timeScope: .allTime)
                ranking.gameCenterDelegate = self
                screen.present(ranking, animated: true)
            }
            call.resolve()
        }
    }
}

extension GameCenterPlugin: GKGameCenterControllerDelegate {
    public func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true)
    }
}
