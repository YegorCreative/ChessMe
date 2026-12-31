import Foundation
import Testing
@testable import ChessMe

@MainActor
private final class ManualClock {
    var time: TimeInterval = 100
}

@MainActor
struct ChessClockTests {
    @Test func presetsHaveExpectedControls() {
        #expect(TimeControl.presets.map(\.title) == ["1+0", "3+2", "5+0", "10+0", "15+10"])
        #expect(PlayConfiguration.passAndPlay.timeControl == nil)
        #expect(PlayConfiguration.table.timeControl == nil)
        #expect(PlayConfiguration.vsComputer().timeControl == nil)
    }

    @Test func moveAddsIncrementAndSwitchesClock() {
        let time = ManualClock()
        var configuration = PlayConfiguration.passAndPlay
        configuration.timeControl = TimeControl(minutes: 3, increment: 2)
        let vm = GameViewModel(configuration: configuration, now: { time.time })
        vm.activateClock(automatic: false)

        time.time += 5
        #expect(vm.attemptMove(from: TestPosition.square("e2"), to: TestPosition.square("e4")) == .moved)
        #expect(vm.clock?.white == 177)
        #expect(vm.clock?.black == 180)
        #expect(vm.clock?.active == .black)

        time.time += 3
        #expect(vm.attemptMove(from: TestPosition.square("e7"), to: TestPosition.square("e5")) == .moved)
        #expect(vm.clock?.white == 177)
        #expect(vm.clock?.black == 179)
        #expect(vm.clock?.active == .white)
        vm.suspendClock()
    }

    @Test func timeoutLosesForFlaggedPlayer() {
        let time = ManualClock()
        var configuration = PlayConfiguration.passAndPlay
        configuration.timeControl = TimeControl(minutes: 1)
        let vm = GameViewModel(configuration: configuration, now: { time.time })
        vm.activateClock(automatic: false)
        time.time += 61
        vm.updateClock()

        #expect(vm.game.status == .timeout(loser: .white))
        #expect(vm.game.status.winner == .black)
        #expect(vm.clock?.white == 0)
        #expect(!vm.isClockRunning)
        #expect(!vm.canInteractWithBoard)
    }

    @Test func timeoutAgainstInsufficientMaterialIsDraw() {
        let state = TestPosition.state([
            "e1": "K", "d1": "R",
            "e8": "k", "g8": "n"
        ])
        let time = ManualClock()
        var configuration = PlayConfiguration.passAndPlay
        configuration.timeControl = TimeControl(minutes: 1)
        let vm = GameViewModel(game: ChessGame(state: state), configuration: configuration, now: { time.time })
        vm.activateClock(automatic: false)
        time.time += 60
        vm.updateClock()

        #expect(vm.game.status == .drawByTimeoutInsufficientMaterial)
        #expect(vm.game.status.winner == nil)
        #expect(vm.game.status.resultDetail?.contains("enough material") == true)
    }

    @Test func suspendedAndPausedClocksDoNotConsumeTime() {
        let time = ManualClock()
        var configuration = PlayConfiguration.table
        configuration.timeControl = TimeControl(minutes: 5)
        let vm = GameViewModel(configuration: configuration, now: { time.time })
        vm.activateClock(automatic: false)
        time.time += 4
        vm.suspendClock()
        time.time += 100
        vm.activateClock(automatic: false)
        vm.updateClock()
        #expect(vm.clock?.white == 296)

        vm.toggleClockPause()
        time.time += 20
        vm.updateClock()
        #expect(vm.clock?.white == 296)
        vm.toggleClockPause()
        time.time += 1
        vm.updateClock()
        #expect(vm.clock?.white == 295)
        vm.suspendClock()
    }

    @Test func clockFormattingShowsTenthsAtTenSecondsAndBelow() {
        #expect(ChessClock.format(180) == "3:00")
        #expect(ChessClock.format(10.1) == "0:11")
        #expect(ChessClock.format(10) == "10.0")
        #expect(ChessClock.format(9.4) == "9.4")
        #expect(ChessClock.format(0) == "0.0")
    }
}
