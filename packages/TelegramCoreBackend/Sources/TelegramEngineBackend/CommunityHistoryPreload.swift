import Postbox
import SwiftSignalKit
import TelegramCore

extension CachedCommunityData {
    public func peerIdsToPreload(_ peers: [PeerId: EnginePeer], limit: Int = 6, activity: (PeerId) -> (unread: Bool, timestamp: Int32)) -> [PeerId] {
        let joined = linkedPeers.map(\.peerId).filter { id in
            switch peers[id] {
            case let .channel(channel)?: return channel.participationStatus == .member
            case .legacyGroup?: return true
            default: return false
            }
        }
        let ordered = joined.map { (id: $0, activity: activity($0)) }.sorted {
            $0.activity.unread == $1.activity.unread ? $0.activity.timestamp > $1.activity.timestamp : $0.activity.unread
        }
        return ordered.prefix(limit).map(\.id)
    }
}

public final class CommunityHistoryPreload {
    private let start: (PeerId) -> Disposable
    private let active = Atomic<[PeerId: Disposable]>(value: [:])

    public init(_ start: @escaping (PeerId) -> Disposable) { self.start = start }

    deinit { update([]) }

    public func update(_ ids: [PeerId]) {
        let wanted = Set(ids)
        var stopped: [Disposable] = []
        _ = active.modify { [start] active in
            stopped = active.filter { !wanted.contains($0.key) }.map(\.value)
            var next = active.filter { wanted.contains($0.key) }
            for id in ids where next[id] == nil { next[id] = start(id) }
            return next
        }
        stopped.forEach { $0.dispose() }
    }
}
