import Foundation
import Testing
@testable import PokerTrainer

struct OfflineSandboxEngineTests {
    @Test
    func sessionStartsWithPlayableHeadsUpHand() {
        let engine = OfflineSandboxEngine()

        let session = engine.startSession(opponentStyle: .balanced)
        let state = session.currentHandState

        #expect(session.handNumber == 1)
        #expect(session.heroPosition == .button)
        #expect(state.street == .preflop)
        #expect(state.heroCards.count == 2)
        #expect(state.villainCards.count == 2)
        #expect(state.boardRunout.count == 5)
        #expect(state.amountToCall == 1)
        #expect(state.legalActions.canCall)
        #expect(!state.isComplete)
    }

    @Test
    func completedHandProducesRecordedHandWithHeroDecisionPoints() {
        let engine = OfflineSandboxEngine()
        let session = engine.startSession(opponentStyle: .careful)

        let completed = engine.applyHeroAction(.fold, to: session)
        let recordedHand = completed.currentHandState.asRecordedHand()

        #expect(completed.currentHandState.isComplete)
        #expect(completed.currentHandState.endReason == .heroFolded)
        #expect(recordedHand != nil)
        #expect(recordedHand?.heroDecisionPoints.count == 1)
        #expect(recordedHand?.heroDecisionPoints.first?.spot.source == .gameMode)
    }

    @Test
    func positionsAlternateAcrossHands() {
        let engine = OfflineSandboxEngine()
        let session = engine.startSession(opponentStyle: .balanced)
        let completed = engine.applyHeroAction(.fold, to: session)

        let next = engine.startNextHand(from: completed, opponentStyle: .balanced)

        #expect(session.heroPosition == .button)
        #expect(next.heroPosition == .bigBlind)
        #expect(next.handNumber == 2)
    }
}
