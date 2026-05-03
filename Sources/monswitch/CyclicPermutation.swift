import Foundation

// MARK: - Next cyclic permutation

/// Returns the **next** assignment in a cyclic family of permutations.
///
/// The first element (index `0`) stays fixed; indices `1 ... n-1` follow the
/// lexicographic “next permutation” step (Narayana–Pandita / Steinhaus–Johnson–Trotter style).
/// When the cycle wraps, the tail is reversed to return to the first arrangement.
///
/// - Parameter current: Current labeling with **1-based** values, e.g. `[1, 2, 3, 4]`
///   where `current[j]` is which monitor label occupies the *j*-th seat in seat order.
/// - Returns: The successor permutation in the cycle.
func getNextCyclicPermutation(_ current: [Int]) -> [Int] {
    var next = current
    let n = next.count
    guard n >= 2 else { return next }

    var i = n - 2
    while i >= 1 && next[i] >= next[i + 1] {
        i -= 1
    }

    if i < 1 {
        let rest = Array(next.dropFirst().reversed())
        return [next[0]] + rest
    }

    var j = n - 1
    while next[j] <= next[i] {
        j -= 1
    }

    next.swapAt(i, j)
    let head = Array(next.prefix(i + 1))
    let tail = Array(next.suffix(from: i + 1).reversed())
    return head + tail
}
