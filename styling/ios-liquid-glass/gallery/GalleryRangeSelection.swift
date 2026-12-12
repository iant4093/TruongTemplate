import Foundation

/// The id each gallery cell uses. TruongCam uses its own `CaptureID`; Noiser and Scaler use `String`.
typealias GalleryItemID = String

/// One Photos-style sweep, frozen to the loaded ordering and selection at touch
/// down. Reversing restores the original selection outside the current range.
struct GalleryRangeSelection: Sendable {
    let orderedIDs: [GalleryItemID]
    let baseline: Set<GalleryItemID>
    let anchor: Int
    let selects: Bool

    init?(orderedIDs: [GalleryItemID], anchorID: GalleryItemID, baseline: Set<GalleryItemID>) {
        guard let anchor = orderedIDs.firstIndex(of: anchorID) else { return nil }
        self.orderedIDs = orderedIDs
        self.baseline = baseline
        self.anchor = anchor
        selects = !baseline.contains(anchorID)
    }

    func selection(through id: GalleryItemID) -> Set<GalleryItemID>? {
        guard let end = orderedIDs.firstIndex(of: id) else { return nil }
        let range = Set(orderedIDs[min(anchor, end)...max(anchor, end)])
        return selects ? baseline.union(range) : baseline.subtracting(range)
    }
}
