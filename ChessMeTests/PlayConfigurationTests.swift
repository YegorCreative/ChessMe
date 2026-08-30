import Testing
@testable import ChessMe

struct PlayConfigurationTests {
    @Test func passAndPlaySeatsTwoHumansAndFlipsByDefault() {
        let configuration = PlayConfiguration.passAndPlay

        #expect(configuration.mode == .passAndPlay)
        #expect(configuration.white == .human)
        #expect(configuration.black == .human)
        #expect(configuration.isLocalTwoPlayer)
        #expect(configuration.orientation == .flipEachTurn)
        #expect(configuration.showsOrientationMenu)
        #expect(!configuration.showsManualFlip)
        #expect(!configuration.hidesNavigationChrome)
    }

    @Test func tableModeKeepsAFixedBoardAndHidesChrome() {
        let configuration = PlayConfiguration.table

        #expect(configuration.mode == .table)
        #expect(configuration.isLocalTwoPlayer)
        #expect(configuration.orientation == .whiteFixed)
        #expect(configuration.hidesNavigationChrome)
        #expect(!configuration.showsOrientationMenu)
        #expect(!configuration.showsManualFlip)
    }

    @Test func vsComputerSeatsAComputerOppositeTheHuman() {
        let white = PlayConfiguration.vsComputer(humanColor: .white, strength: .challenging)
        #expect(white.white == .human)
        #expect(white.black == .computer)
        #expect(white.participant(for: .black) == .computer)
        #expect(white.computerStrength == .challenging)
        #expect(white.orientation == .whiteFixed)
        #expect(white.showsManualFlip)

        let black = PlayConfiguration.vsComputer(humanColor: .black, strength: .learning)
        #expect(black.white == .computer)
        #expect(black.black == .human)
        #expect(black.orientation == .blackFixed)
    }

    @Test func computerStrengthMapsToIntendedStockfishControls() {
        #expect(ComputerStrength.learning.intendedSkillLevel == 3)
        #expect(ComputerStrength.casual.intendedSkillLevel == 8)
        #expect(ComputerStrength.challenging.intendedSkillLevel == 15)
        #expect(ComputerStrength.expert.intendedSkillLevel == 20)
        #expect(ComputerStrength.learning.intendedUCIElo < ComputerStrength.expert.intendedUCIElo)
    }
}
