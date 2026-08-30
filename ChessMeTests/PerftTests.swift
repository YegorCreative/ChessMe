import Testing
@testable import ChessMe

struct PerftTests {
    @Test func startingPositionDepth1() {
        #expect(ChessPerft.nodeCount(depth: 1, from: .standard) == 20)
    }

    @Test func startingPositionDepth2() {
        #expect(ChessPerft.nodeCount(depth: 2, from: .standard) == 400)
    }

    @Test func startingPositionDepth3() {
        #expect(ChessPerft.nodeCount(depth: 3, from: .standard) == 8_902)
    }
}
