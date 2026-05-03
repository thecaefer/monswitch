import CoreGraphics
import Foundation

// MARK: - DisplayInfo

/// Stable metadata for an attached display, used for grouping and keys.
///
/// On many Macs, `CGDirectDisplayID` is tied to the physical Thunderbolt / DisplayPort
/// framebuffer slot. The same cable/port tends to yield the same ID across reconnects
/// and reboots, even when two monitors share the same vendor / model / serial in EDID.
struct DisplayInfo {
    let displayID: CGDirectDisplayID

    /// Hex form of `CGDirectDisplayID`, e.g. `"0x04271D3A"`. Primary sort / map key.
    let stableKey: String

    let vendorNumber: UInt32
    let modelNumber: UInt32
    let serialNumber: UInt32
    let screenWidthMM: Double
    let screenHeightMM: Double

    var readableDescription: String {
        let bounds = CGDisplayBounds(displayID)
        return "Display \(stableKey) (\(Int(bounds.width))×\(Int(bounds.height)) px)"
    }
}

// MARK: - Queries

func getDisplayInfo(for displayID: CGDirectDisplayID) -> DisplayInfo {
    let size = CGDisplayScreenSize(displayID)
    return DisplayInfo(
        displayID: displayID,
        stableKey: String(format: "0x%08X", displayID),
        vendorNumber: CGDisplayVendorNumber(displayID),
        modelNumber: CGDisplayModelNumber(displayID),
        serialNumber: CGDisplaySerialNumber(displayID),
        screenWidthMM: Double(size.width),
        screenHeightMM: Double(size.height)
    )
}

/// All non-built-in displays currently online (typically external panels).
func externalDisplayIDs() -> [CGDirectDisplayID] {
    var count: UInt32 = 0
    CGGetOnlineDisplayList(32, nil, &count)
    var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
    CGGetOnlineDisplayList(count, &ids, &count)
    return ids.filter { CGDisplayIsBuiltin($0) == 0 }
}
