import Postbox
import SwiftSignalKit
import TelegramCore
import TelegramEngineBackend
import XCTest

final class CommunityHistoryPreloadTests: XCTestCase {
    func testJoinedGroupsAreLoadedUnreadFirstThenNewest() {
        let peers = known([channel(1, .member), channel(2, .left), channel(3, .member), channel(4, .member), channel(5, .kicked)])
        let community = CachedCommunityData().withUpdatedLinkedPeers((1 ... 6).map { .init(peerId: id($0), visible: nil, canViewHistory: true) })
        let activity: [PeerId: (Bool, Int32)] = [id(1): (false, 10), id(3): (false, 30), id(4): (true, 5)]
        let ids = { community.peerIdsToPreload(peers, limit: $0) { activity[$0]! } }
        XCTAssertEqual(ids(20), [id(4), id(3), id(1)])
        XCTAssertEqual(ids(2), [id(4), id(3)])
    }

    func testEachGroupIsStartedOnceAndStoppedWhenNoLongerWanted() {
        var started: [PeerId] = [], stopped: [PeerId] = []
        var preload: CommunityHistoryPreload? = CommunityHistoryPreload { id in
            started.append(id)
            return ActionDisposable { stopped.append(id) }
        }
        preload?.update([id(1), id(2)])
        preload?.update([id(2), id(3)])
        XCTAssertEqual(started, [id(1), id(2), id(3)])
        XCTAssertEqual(stopped, [id(1)])
        preload = nil
        XCTAssertEqual(Set(stopped), [id(1), id(2), id(3)])
        XCTAssertEqual(stopped.count, 3)
    }

    private func id(_ value: Int64) -> PeerId { PeerId(namespace: Namespaces.Peer.CloudChannel, id: ._internalFromInt64Value(value)) }

    private func channel(_ value: Int64, _ status: TelegramChannelParticipationStatus) -> Peer {
        TelegramChannel(id: id(value), accessHash: nil, title: "Group", username: nil, photo: [], creationDate: 0, version: 0, participationStatus: status, info: .group(.init(flags: [])), flags: [], restrictionInfo: nil, adminRights: nil, bannedRights: nil, defaultBannedRights: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil)
    }

    private func known(_ peers: [Peer]) -> [PeerId: EnginePeer] {
        Dictionary(uniqueKeysWithValues: peers.map { ($0.id, EnginePeer($0)) })
    }
}
