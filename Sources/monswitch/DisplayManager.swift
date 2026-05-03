import AppKit
import CoreGraphics
import Foundation

// MARK: - DisplayManager

/// Applies the next cyclic permutation of on-screen positions for groups of
/// physically identical external monitors (same vendor / model / serial).
///
/// Fully stateless: every action derives the next layout from current geometry only.
final class DisplayManager {

    static let shared = DisplayManager()

    /// Called on the main queue with status text (shown e.g. as the menu-bar tooltip).
    var onStatusChange: ((String) -> Void)?

    private init() {}

    // MARK: Public

    func rotateArrangementByCyclicPermutation() {
        let ids = externalDisplayIDs()
        guard !ids.isEmpty else {
            notify("No external displays connected")
            return
        }

        let snapshots: [ExternalDisplaySnapshot] = ids.map { id in
            let info = getDisplayInfo(for: id)
            let bounds = CGDisplayBounds(id)
            return ExternalDisplaySnapshot(
                id: id,
                info: info,
                originX: Int(bounds.origin.x),
                originY: Int(bounds.origin.y)
            )
        }

        let grouped = Dictionary(grouping: snapshots) { snapshot in
            HardwareIdentityKey(
                vendor: snapshot.info.vendorNumber,
                model: snapshot.info.modelNumber,
                serial: snapshot.info.serialNumber
            ).rawValue
        }

        var moves: [DisplayMove] = []

        for (_, group) in grouped where group.count >= 2 {
            guard let groupMoves = Self.movesForNextPermutation(group: group) else {
                notify("Ambiguous layout for a monitor group — please check positions")
                return
            }
            moves.append(contentsOf: groupMoves)
        }

        guard !moves.isEmpty else {
            notify("No group with two or more identical monitors")
            return
        }

        applyMoves(moves)
    }

    // MARK: Private — permutation

    /// Sorts monitors by `stableKey`, sorts seat positions by `(x, y)`, infers the
    /// current bijection as 1-based labels, steps to the next permutation, returns
    /// `(displayID, targetX, targetY)` for CoreGraphics.
    private static func movesForNextPermutation(group: [ExternalDisplaySnapshot]) -> [DisplayMove]? {
        let count = group.count
        let monitors = group.sorted { $0.info.stableKey < $1.info.stableKey }

        let sortedSeats: [(x: Int, y: Int)] = monitors
            .map { ($0.originX, $0.originY) }
            .sorted { a, b in
                if a.x != b.x { return a.x < b.x }
                return a.y < b.y
            }

        var seatKeyToMonitorIndex: [String: Int] = [:]
        for (index, monitor) in monitors.enumerated() {
            let key = CoordinateKey(x: monitor.originX, y: monitor.originY).rawValue
            if seatKeyToMonitorIndex[key] != nil { return nil }
            seatKeyToMonitorIndex[key] = index
        }

        var currentLabels = [Int](repeating: 0, count: count)
        for seatIndex in 0..<count {
            let seat = sortedSeats[seatIndex]
            let key = CoordinateKey(x: seat.x, y: seat.y).rawValue
            guard let monitorIndex = seatKeyToMonitorIndex[key] else { return nil }
            currentLabels[seatIndex] = monitorIndex + 1
        }

        guard Set(currentLabels).count == count else { return nil }

        let nextLabels: [Int]
        if count == 2 {
            // With the first seat fixed, the general algorithm does not advance for n == 2;
            // swap the two assignments explicitly.
            nextLabels = currentLabels == [1, 2] ? [2, 1] : [1, 2]
        } else {
            nextLabels = getNextCyclicPermutation(currentLabels)
        }

        var result: [DisplayMove] = []
        result.reserveCapacity(count)
        for seatIndex in 0..<count {
            let monitorIndex = nextLabels[seatIndex] - 1
            let displayID = monitors[monitorIndex].id
            let target = sortedSeats[seatIndex]
            result.append(DisplayMove(displayID: displayID, x: target.x, y: target.y))
        }
        return result
    }

    // MARK: Private — CoreGraphics

    private func applyMoves(_ moves: [DisplayMove]) {
        var config: CGDisplayConfigRef?
        guard CGBeginDisplayConfiguration(&config) == CGError.success else {
            notify("Could not start display configuration")
            return
        }

        for move in moves {
            CGConfigureDisplayOrigin(config, move.displayID, Int32(move.x), Int32(move.y))
        }

        let error = CGCompleteDisplayConfiguration(config, .forSession)
        if error == CGError.success {
            notify("Positions switched")
        } else {
            notify("Could not apply layout (error \(error.rawValue))")
        }
    }

    private func notify(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.onStatusChange?(message)
        }
    }
}

// MARK: - Supporting types

private struct ExternalDisplaySnapshot {
    let id: CGDirectDisplayID
    let info: DisplayInfo
    let originX: Int
    let originY: Int
}

private struct DisplayMove {
    let displayID: CGDirectDisplayID
    let x: Int
    let y: Int
}

private struct HardwareIdentityKey {
    let vendor: UInt32
    let model: UInt32
    let serial: UInt32

    var rawValue: String {
        "\(vendor)-\(model)-\(serial)"
    }
}

private struct CoordinateKey {
    let x: Int
    let y: Int

    var rawValue: String {
        "\(x),\(y)"
    }
}
