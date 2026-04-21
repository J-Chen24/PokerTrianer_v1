import Foundation

struct OfflineSandboxEngine {
    private let estimator = HandStrengthEstimator()
    private let boardTextureClassifier = BoardTextureClassifier()
    private let defaultStack = 100
    private let smallBlind = 1
    private let bigBlind = 2

    func startSession(
        opponentStyle: SandboxAgentStyle? = nil,
        heroStartingStack: Int = 100,
        villainStartingStack: Int = 100
    ) -> GameSessionState {
        let style = opponentStyle ?? SandboxAgentStyle.allCases.randomElement() ?? .balanced
        return makeSession(
            sessionID: UUID(),
            handNumber: 1,
            heroStack: heroStartingStack,
            villainStack: villainStartingStack,
            heroPosition: .button,
            opponentStyle: style
        )
    }

    func resetSession(opponentStyle: SandboxAgentStyle? = nil) -> GameSessionState {
        startSession(opponentStyle: opponentStyle, heroStartingStack: defaultStack, villainStartingStack: defaultStack)
    }

    func startNextHand(from session: GameSessionState, opponentStyle: SandboxAgentStyle? = nil) -> GameSessionState {
        let nextHeroPosition: Position = session.heroPosition == .button ? .bigBlind : .button
        let heroStack = toppedUpStack(from: session.heroStack)
        let villainStack = toppedUpStack(from: session.villainStack)
        return makeSession(
            sessionID: session.sessionID,
            handNumber: session.handNumber + 1,
            heroStack: heroStack,
            villainStack: villainStack,
            heroPosition: nextHeroPosition,
            opponentStyle: opponentStyle ?? session.currentHandState.opponentStyle
        )
    }

    func applyHeroAction(_ actionType: ActionType, to session: GameSessionState) -> GameSessionState {
        let state = session.currentHandState
        guard !state.isComplete else {
            return session
        }

        let heroAction = heroAction(for: actionType, in: state)
        var handState = appendHeroDecision(action: heroAction, to: state)

        switch heroAction.type {
        case .fold:
            handState = completeHand(from: handState, endReason: .heroFolded, winner: .villain)
        case .check:
            handState = resolveHeroCheck(from: handState)
        case .call:
            handState = resolveHeroCall(from: handState, amount: heroAction.amount)
        case .raise:
            handState = resolveHeroRaise(from: handState, totalContribution: heroAction.amount)
        }

        return GameSessionState(
            sessionID: session.sessionID,
            handNumber: session.handNumber,
            smallBlind: session.smallBlind,
            bigBlind: session.bigBlind,
            heroStack: handState.heroStack,
            villainStack: handState.villainStack,
            heroPosition: session.heroPosition,
            currentHandState: handState
        )
    }

    private func makeSession(
        sessionID: UUID,
        handNumber: Int,
        heroStack: Int,
        villainStack: Int,
        heroPosition: Position,
        opponentStyle: SandboxAgentStyle
    ) -> GameSessionState {
        let handState = startHand(
            heroStack: heroStack,
            villainStack: villainStack,
            heroPosition: heroPosition,
            opponentStyle: opponentStyle
        )

        return GameSessionState(
            sessionID: sessionID,
            handNumber: handNumber,
            smallBlind: smallBlind,
            bigBlind: bigBlind,
            heroStack: handState.heroStack,
            villainStack: handState.villainStack,
            heroPosition: heroPosition,
            currentHandState: handState
        )
    }

    private func startHand(
        heroStack: Int,
        villainStack: Int,
        heroPosition: Position,
        opponentStyle: SandboxAgentStyle
    ) -> GameHandState {
        var deck = fullDeck().shuffled()
        let heroCards = Array(deck.prefix(2))
        deck.removeFirst(2)
        let villainCards = Array(deck.prefix(2))
        deck.removeFirst(2)
        let boardRunout = Array(deck.prefix(5))

        let handID = UUID()
        let createdAt = Date()
        let heroPostsSmallBlind = heroPosition == .button
        let heroPosted = heroPostsSmallBlind ? smallBlind : bigBlind
        let villainPosted = heroPostsSmallBlind ? bigBlind : smallBlind
        let heroRemaining = max(heroStack - heroPosted, 0)
        let villainRemaining = max(villainStack - villainPosted, 0)
        let pot = heroPosted + villainPosted
        let actions = [
            RecordedHandActionEvent(
                actor: .system,
                street: .preflop,
                action: .check,
                potSizeAfterAction: pot,
                note: "Blinds posted \(smallBlind)/\(bigBlind)."
            )
        ]

        let baseState = GameHandState(
            id: handID,
            createdAt: createdAt,
            heroCards: heroCards,
            villainCards: villainCards,
            boardRunout: boardRunout,
            heroPosition: heroPosition,
            opponentStyle: opponentStyle,
            startingStack: heroStack,
            heroStack: heroRemaining,
            villainStack: villainRemaining,
            street: .preflop,
            visibleBoard: [],
            potSize: pot,
            effectiveStack: min(heroRemaining, villainRemaining),
            amountToCall: heroPostsSmallBlind ? 1 : 0,
            minimumRaiseTotal: heroPostsSmallBlind ? minimumRaiseTotal(forFacingAmount: 1, currentContribution: heroPosted, stack: heroRemaining) : minimumRaiseTotal(forFacingAmount: 0, currentContribution: heroPosted, stack: heroRemaining),
            actions: actions,
            heroDecisionPoints: [],
            legalActions: legalActions(for: .preflop, amountToCall: heroPostsSmallBlind ? 1 : 0, currentContribution: heroPosted, remainingStack: heroRemaining),
            prompt: heroPostsSmallBlind ? "You are the button and small blind. Complete, fold, or raise." : "",
            isComplete: false,
            resultSummary: nil,
            endReason: nil,
            heroStackDelta: nil,
            villainStackDelta: nil,
            preflopAggressor: nil,
            heroCommittedThisStreet: heroPosted,
            villainCommittedThisStreet: villainPosted
        )

        if heroPostsSmallBlind {
            return baseState
        }

        return resolveVillainFirstInPreflop(from: baseState)
    }

    private func resolveVillainFirstInPreflop(from state: GameHandState) -> GameHandState {
        let decision = villainFirstInDecision(style: state.opponentStyle)
        var next = state

        switch decision {
        case .fold:
            next = appendVillainEvent(
                action: .fold,
                note: "\(state.opponentStyle.title) folded the button.",
                to: next,
                potSizeAfterAction: next.potSize
            )
            return completeHand(from: next, endReason: .villainFolded, winner: .hero)
        case .check:
            next = appendVillainEvent(
                action: PlayerAction(type: .call, amount: 1),
                note: "\(state.opponentStyle.title) limped the button.",
                to: next,
                potSizeAfterAction: next.potSize + 1
            )
            next = applyContribution(to: next, actor: .villain, amount: 1)
            return heroDecisionState(
                from: next,
                amountToCall: 0,
                prompt: "\(state.opponentStyle.title) limped. Check or raise from the big blind?"
            )
        case .call:
            return heroDecisionState(
                from: next,
                amountToCall: 0,
                prompt: "\(state.opponentStyle.title) limped. Check or raise from the big blind?"
            )
        case .raise:
            let total = preflopOpenSize(for: state.opponentStyle)
            let extra = max(total - state.villainCommittedThisStreet, 0)
            next = appendVillainEvent(
                action: PlayerAction(type: .raise, amount: total),
                note: "\(state.opponentStyle.title) opened the button.",
                to: next,
                potSizeAfterAction: next.potSize + extra
            )
            next = applyContribution(to: next, actor: .villain, amount: extra)
            next = replacing(next, preflopAggressor: .villain)
            return heroDecisionState(
                from: next,
                amountToCall: max(total - next.heroCommittedThisStreet, 0),
                prompt: "\(state.opponentStyle.title) opened to \(total). Choose a response."
            )
        }
    }

    private func resolveHeroCheck(from state: GameHandState) -> GameHandState {
        if heroActsFirst(on: state.street, heroPosition: state.heroPosition) {
            return resolveVillainAfterHeroCheck(from: state)
        }

        return advanceStreetOrShowdown(from: state)
    }

    private func resolveHeroCall(from state: GameHandState, amount: Int) -> GameHandState {
        var next = applyContribution(to: state, actor: .hero, amount: amount)

        if next.street == .preflop, next.preflopAggressor == nil, next.amountToCall > 0 {
            next = replacing(next, preflopAggressor: .villain)
        }

        return advanceStreetOrShowdown(from: next)
    }

    private func resolveHeroRaise(from state: GameHandState, totalContribution: Int) -> GameHandState {
        let extra = max(totalContribution - state.heroCommittedThisStreet, 0)
        var next = applyContribution(to: state, actor: .hero, amount: extra)
        if next.street == .preflop {
            next = replacing(next, preflopAggressor: .hero)
        }

        let villainAction = villainResponseToHeroRaise(in: next, totalContribution: totalContribution)

        switch villainAction.type {
        case .fold:
            next = appendVillainEvent(
                action: villainAction,
                note: "\(next.opponentStyle.title) folded to the raise.",
                to: next,
                potSizeAfterAction: next.potSize
            )
            return completeHand(from: next, endReason: .villainFolded, winner: .hero)
        case .call:
            next = appendVillainEvent(
                action: villainAction,
                note: "\(next.opponentStyle.title) called the raise.",
                to: next,
                potSizeAfterAction: next.potSize + villainAction.amount
            )
            next = applyContribution(to: next, actor: .villain, amount: villainAction.amount)
            return advanceStreetOrShowdown(from: next)
        case .check, .raise:
            return completeHand(from: next, endReason: .handExpired, winner: nil)
        }
    }

    private func resolveVillainAfterHeroCheck(from state: GameHandState) -> GameHandState {
        let villainAction = villainPostflopAction(
            actingFirst: false,
            state: state
        )
        var next = state

        switch villainAction.type {
        case .check:
            next = appendVillainEvent(
                action: .check,
                note: "\(state.opponentStyle.title) checked back.",
                to: next,
                potSizeAfterAction: next.potSize
            )
            return advanceStreetOrShowdown(from: next)
        case .raise:
            next = appendVillainEvent(
                action: villainAction,
                note: "\(state.opponentStyle.title) bet \(villainAction.amount).",
                to: next,
                potSizeAfterAction: next.potSize + villainAction.amount
            )
            next = applyContribution(to: next, actor: .villain, amount: villainAction.amount)
            return heroDecisionState(
                from: next,
                amountToCall: villainAction.amount,
                prompt: "\(state.opponentStyle.title) bet \(villainAction.amount). Call, fold, or raise?"
            )
        case .fold, .call:
            return completeHand(from: next, endReason: .handExpired, winner: nil)
        }
    }

    private func resolveVillainFirstPostflop(from state: GameHandState) -> GameHandState {
        let villainAction = villainPostflopAction(
            actingFirst: true,
            state: state
        )
        var next = state

        switch villainAction.type {
        case .check:
            next = appendVillainEvent(
                action: .check,
                note: "\(state.opponentStyle.title) checked.",
                to: next,
                potSizeAfterAction: next.potSize
            )
            return heroDecisionState(
                from: next,
                amountToCall: 0,
                prompt: heroPromptWhenCheckedTo(on: next)
            )
        case .raise:
            next = appendVillainEvent(
                action: villainAction,
                note: "\(state.opponentStyle.title) led \(villainAction.amount).",
                to: next,
                potSizeAfterAction: next.potSize + villainAction.amount
            )
            next = applyContribution(to: next, actor: .villain, amount: villainAction.amount)
            return heroDecisionState(
                from: next,
                amountToCall: villainAction.amount,
                prompt: "\(state.opponentStyle.title) bet \(villainAction.amount). Choose a response."
            )
        case .fold, .call:
            return completeHand(from: next, endReason: .handExpired, winner: nil)
        }
    }

    private func advanceStreetOrShowdown(from state: GameHandState) -> GameHandState {
        guard let nextStreet = nextStreet(after: state.street) else {
            return showdownState(from: state)
        }

        var next = GameHandState(
            id: state.id,
            createdAt: state.createdAt,
            heroCards: state.heroCards,
            villainCards: state.villainCards,
            boardRunout: state.boardRunout,
            heroPosition: state.heroPosition,
            opponentStyle: state.opponentStyle,
            startingStack: state.startingStack,
            heroStack: state.heroStack,
            villainStack: state.villainStack,
            street: nextStreet,
            visibleBoard: board(for: nextStreet, runout: state.boardRunout),
            potSize: state.potSize,
            effectiveStack: min(state.heroStack, state.villainStack),
            amountToCall: 0,
            minimumRaiseTotal: nil,
            actions: state.actions,
            heroDecisionPoints: state.heroDecisionPoints,
            legalActions: LegalActions(
                canFold: false,
                canCheck: false,
                canCall: false,
                canRaise: false,
                minimumRaiseTotal: nil
            ),
            prompt: "",
            isComplete: false,
            resultSummary: nil,
            endReason: nil,
            heroStackDelta: nil,
            villainStackDelta: nil,
            preflopAggressor: state.preflopAggressor,
            heroCommittedThisStreet: 0,
            villainCommittedThisStreet: 0
        )

        if heroActsFirst(on: nextStreet, heroPosition: next.heroPosition) {
            next = heroDecisionState(
                from: next,
                amountToCall: 0,
                prompt: "Action is on you on the \(nextStreet.title.lowercased())."
            )
            return next
        }

        return resolveVillainFirstPostflop(from: next)
    }

    private func showdownState(from state: GameHandState) -> GameHandState {
        let board = board(for: .river, runout: state.boardRunout)
        let heroScore = handScore(cards: state.heroCards, board: board)
        let villainScore = handScore(cards: state.villainCards, board: board)

        if heroScore > villainScore {
            return completeHand(from: replacing(state, visibleBoard: board), endReason: .showdown, winner: .hero, resultSummary: "Hero won the showdown.")
        }

        if villainScore > heroScore {
            return completeHand(from: replacing(state, visibleBoard: board), endReason: .showdown, winner: .villain, resultSummary: "Villain won the showdown.")
        }

        return completeHand(from: replacing(state, visibleBoard: board), endReason: .showdown, winner: nil, resultSummary: "Showdown ended in a tie.")
    }

    private func completeHand(
        from state: GameHandState,
        endReason: RecordedHandEndReason,
        winner: RecordedHandActor?,
        resultSummary: String? = nil
    ) -> GameHandState {
        let heroFinalStack: Int
        let villainFinalStack: Int

        switch winner {
        case .hero:
            heroFinalStack = state.heroStack + state.potSize
            villainFinalStack = state.villainStack
        case .villain:
            heroFinalStack = state.heroStack
            villainFinalStack = state.villainStack + state.potSize
        case .system, nil:
            let split = state.potSize / 2
            heroFinalStack = state.heroStack + split
            villainFinalStack = state.villainStack + (state.potSize - split)
        }

        return GameHandState(
            id: state.id,
            createdAt: state.createdAt,
            heroCards: state.heroCards,
            villainCards: state.villainCards,
            boardRunout: state.boardRunout,
            heroPosition: state.heroPosition,
            opponentStyle: state.opponentStyle,
            startingStack: state.startingStack,
            heroStack: heroFinalStack,
            villainStack: villainFinalStack,
            street: state.street,
            visibleBoard: endReason == .showdown ? board(for: .river, runout: state.boardRunout) : state.visibleBoard,
            potSize: state.potSize,
            effectiveStack: min(heroFinalStack, villainFinalStack),
            amountToCall: 0,
            minimumRaiseTotal: nil,
            actions: state.actions,
            heroDecisionPoints: state.heroDecisionPoints,
            legalActions: LegalActions(
                canFold: false,
                canCheck: false,
                canCall: false,
                canRaise: false,
                minimumRaiseTotal: nil
            ),
            prompt: "Hand complete.",
            isComplete: true,
            resultSummary: resultSummary ?? defaultResultSummary(for: endReason),
            endReason: endReason,
            heroStackDelta: heroFinalStack - state.startingStack,
            villainStackDelta: villainFinalStack - state.startingStack,
            preflopAggressor: state.preflopAggressor,
            heroCommittedThisStreet: state.heroCommittedThisStreet,
            villainCommittedThisStreet: state.villainCommittedThisStreet
        )
    }

    private func heroDecisionState(from state: GameHandState, amountToCall: Int, prompt: String) -> GameHandState {
        let minimumRaise = minimumRaiseTotal(
            forFacingAmount: amountToCall,
            currentContribution: state.heroCommittedThisStreet,
            stack: state.heroStack
        )

        return GameHandState(
            id: state.id,
            createdAt: state.createdAt,
            heroCards: state.heroCards,
            villainCards: state.villainCards,
            boardRunout: state.boardRunout,
            heroPosition: state.heroPosition,
            opponentStyle: state.opponentStyle,
            startingStack: state.startingStack,
            heroStack: state.heroStack,
            villainStack: state.villainStack,
            street: state.street,
            visibleBoard: state.visibleBoard,
            potSize: state.potSize,
            effectiveStack: min(state.heroStack, state.villainStack),
            amountToCall: amountToCall,
            minimumRaiseTotal: minimumRaise,
            actions: state.actions,
            heroDecisionPoints: state.heroDecisionPoints,
            legalActions: legalActions(
                for: state.street,
                amountToCall: amountToCall,
                currentContribution: state.heroCommittedThisStreet,
                remainingStack: state.heroStack
            ),
            prompt: prompt,
            isComplete: false,
            resultSummary: nil,
            endReason: nil,
            heroStackDelta: nil,
            villainStackDelta: nil,
            preflopAggressor: state.preflopAggressor,
            heroCommittedThisStreet: state.heroCommittedThisStreet,
            villainCommittedThisStreet: state.villainCommittedThisStreet
        )
    }

    private func appendHeroDecision(action: PlayerAction, to state: GameHandState) -> GameHandState {
        let spot = makeDecisionSpot(from: state)
        let event = RecordedHandActionEvent(
            actor: .hero,
            street: state.street,
            action: action,
            potSizeAfterAction: potSizeAfterHeroAction(action, state: state),
            note: nil
        )
        let decision = RecordedHeroDecisionPoint(
            recordedHandID: state.id,
            decisionIndex: state.heroDecisionPoints.count,
            spot: spot,
            selectedAction: action,
            street: state.street,
            actionOrderIndex: state.actions.count
        )

        return GameHandState(
            id: state.id,
            createdAt: state.createdAt,
            heroCards: state.heroCards,
            villainCards: state.villainCards,
            boardRunout: state.boardRunout,
            heroPosition: state.heroPosition,
            opponentStyle: state.opponentStyle,
            startingStack: state.startingStack,
            heroStack: state.heroStack,
            villainStack: state.villainStack,
            street: state.street,
            visibleBoard: state.visibleBoard,
            potSize: state.potSize,
            effectiveStack: state.effectiveStack,
            amountToCall: state.amountToCall,
            minimumRaiseTotal: state.minimumRaiseTotal,
            actions: state.actions + [event],
            heroDecisionPoints: state.heroDecisionPoints + [decision],
            legalActions: state.legalActions,
            prompt: state.prompt,
            isComplete: state.isComplete,
            resultSummary: state.resultSummary,
            endReason: state.endReason,
            heroStackDelta: state.heroStackDelta,
            villainStackDelta: state.villainStackDelta,
            preflopAggressor: state.preflopAggressor,
            heroCommittedThisStreet: state.heroCommittedThisStreet,
            villainCommittedThisStreet: state.villainCommittedThisStreet
        )
    }

    private func appendVillainEvent(
        action: PlayerAction,
        note: String,
        to state: GameHandState,
        potSizeAfterAction: Int
    ) -> GameHandState {
        let event = RecordedHandActionEvent(
            actor: .villain,
            street: state.street,
            action: action,
            potSizeAfterAction: potSizeAfterAction,
            note: note
        )

        return GameHandState(
            id: state.id,
            createdAt: state.createdAt,
            heroCards: state.heroCards,
            villainCards: state.villainCards,
            boardRunout: state.boardRunout,
            heroPosition: state.heroPosition,
            opponentStyle: state.opponentStyle,
            startingStack: state.startingStack,
            heroStack: state.heroStack,
            villainStack: state.villainStack,
            street: state.street,
            visibleBoard: state.visibleBoard,
            potSize: state.potSize,
            effectiveStack: state.effectiveStack,
            amountToCall: state.amountToCall,
            minimumRaiseTotal: state.minimumRaiseTotal,
            actions: state.actions + [event],
            heroDecisionPoints: state.heroDecisionPoints,
            legalActions: state.legalActions,
            prompt: state.prompt,
            isComplete: state.isComplete,
            resultSummary: state.resultSummary,
            endReason: state.endReason,
            heroStackDelta: state.heroStackDelta,
            villainStackDelta: state.villainStackDelta,
            preflopAggressor: state.preflopAggressor,
            heroCommittedThisStreet: state.heroCommittedThisStreet,
            villainCommittedThisStreet: state.villainCommittedThisStreet
        )
    }

    private func applyContribution(to state: GameHandState, actor: RecordedHandActor, amount: Int) -> GameHandState {
        let pot = state.potSize + amount
        let heroStack = actor == .hero ? max(state.heroStack - amount, 0) : state.heroStack
        let villainStack = actor == .villain ? max(state.villainStack - amount, 0) : state.villainStack
        let heroContribution = actor == .hero ? state.heroCommittedThisStreet + amount : state.heroCommittedThisStreet
        let villainContribution = actor == .villain ? state.villainCommittedThisStreet + amount : state.villainCommittedThisStreet

        return GameHandState(
            id: state.id,
            createdAt: state.createdAt,
            heroCards: state.heroCards,
            villainCards: state.villainCards,
            boardRunout: state.boardRunout,
            heroPosition: state.heroPosition,
            opponentStyle: state.opponentStyle,
            startingStack: state.startingStack,
            heroStack: heroStack,
            villainStack: villainStack,
            street: state.street,
            visibleBoard: state.visibleBoard,
            potSize: pot,
            effectiveStack: min(heroStack, villainStack),
            amountToCall: state.amountToCall,
            minimumRaiseTotal: state.minimumRaiseTotal,
            actions: state.actions,
            heroDecisionPoints: state.heroDecisionPoints,
            legalActions: state.legalActions,
            prompt: state.prompt,
            isComplete: state.isComplete,
            resultSummary: state.resultSummary,
            endReason: state.endReason,
            heroStackDelta: state.heroStackDelta,
            villainStackDelta: state.villainStackDelta,
            preflopAggressor: state.preflopAggressor,
            heroCommittedThisStreet: heroContribution,
            villainCommittedThisStreet: villainContribution
        )
    }

    private func replacing(
        _ state: GameHandState,
        visibleBoard: [Card]? = nil,
        preflopAggressor: RecordedHandActor? = nil
    ) -> GameHandState {
        GameHandState(
            id: state.id,
            createdAt: state.createdAt,
            heroCards: state.heroCards,
            villainCards: state.villainCards,
            boardRunout: state.boardRunout,
            heroPosition: state.heroPosition,
            opponentStyle: state.opponentStyle,
            startingStack: state.startingStack,
            heroStack: state.heroStack,
            villainStack: state.villainStack,
            street: state.street,
            visibleBoard: visibleBoard ?? state.visibleBoard,
            potSize: state.potSize,
            effectiveStack: state.effectiveStack,
            amountToCall: state.amountToCall,
            minimumRaiseTotal: state.minimumRaiseTotal,
            actions: state.actions,
            heroDecisionPoints: state.heroDecisionPoints,
            legalActions: state.legalActions,
            prompt: state.prompt,
            isComplete: state.isComplete,
            resultSummary: state.resultSummary,
            endReason: state.endReason,
            heroStackDelta: state.heroStackDelta,
            villainStackDelta: state.villainStackDelta,
            preflopAggressor: preflopAggressor ?? state.preflopAggressor,
            heroCommittedThisStreet: state.heroCommittedThisStreet,
            villainCommittedThisStreet: state.villainCommittedThisStreet
        )
    }

    private func makeDecisionSpot(from state: GameHandState) -> DecisionSpot {
        DecisionSpot(
            heroCards: state.heroCards,
            communityCards: state.visibleBoard,
            potSize: state.potSize,
            effectiveStack: min(state.heroStack, state.villainStack),
            heroPosition: state.heroPosition,
            street: state.street,
            scenarioType: scenarioType(for: state),
            difficulty: difficulty(for: state),
            source: .gameMode,
            amountToCall: state.amountToCall,
            minimumRaiseTotal: state.minimumRaiseTotal
        )
    }

    private func scenarioType(for state: GameHandState) -> SpotScenarioType {
        if state.street == .preflop {
            return .preflopFacingRaise
        }

        if state.street == .flop, state.amountToCall == 0, state.preflopAggressor == .hero {
            return .cBetDecision
        }

        if state.street == .river, state.amountToCall > 0 {
            return .bluffCatch
        }

        if state.amountToCall > 0, state.street == .flop || state.street == .turn {
            return .facingBet
        }

        return .valueBet
    }

    private func difficulty(for state: GameHandState) -> SpotDifficulty {
        if state.street == .preflop {
            return .easy
        }

        let pressure = Double(state.amountToCall) / Double(max(state.potSize, 1))
        if state.street == .river || pressure >= 0.65 {
            return .hard
        }

        if state.street == .turn {
            return pressure >= 0.45 ? .hard : .medium
        }

        let texture = boardTextureClassifier.profile(forBoard: state.visibleBoard)
        if pressure <= 0.22, texture.category == .dry || texture.category == .semiWet {
            return .easy
        }

        return .medium
    }

    private func villainFirstInDecision(style: SandboxAgentStyle) -> ActionType {
        let roll = Double.random(in: 0...1)

        switch style {
        case .careful:
            if roll < 0.20 { return .fold }
            if roll < 0.58 { return .check }
            return .raise
        case .balanced:
            if roll < 0.08 { return .fold }
            if roll < 0.38 { return .check }
            return .raise
        case .splashy:
            if roll < 0.03 { return .fold }
            if roll < 0.18 { return .check }
            return .raise
        }
    }

    private func preflopOpenSize(for style: SandboxAgentStyle) -> Int {
        switch style {
        case .careful:
            return 5
        case .balanced:
            return 6
        case .splashy:
            return 7
        }
    }

    private func villainResponseToHeroRaise(in state: GameHandState, totalContribution: Int) -> PlayerAction {
        let currentVillainContribution = state.villainCommittedThisStreet
        let extraToCall = max(totalContribution - currentVillainContribution, 0)
        let villainSpot = DecisionSpot(
            heroCards: state.villainCards,
            communityCards: state.visibleBoard,
            potSize: state.potSize,
            effectiveStack: min(state.heroStack, state.villainStack),
            heroPosition: state.heroPosition == .button ? .bigBlind : .button,
            street: state.street,
            scenarioType: state.street == .preflop ? .preflopFacingRaise : .facingBet,
            difficulty: difficulty(for: state),
            amountToCall: extraToCall,
            minimumRaiseTotal: nil
        )

        let strength = estimator.estimate(for: villainSpot)
        let pressure = Double(extraToCall) / Double(max(state.potSize, 1))
        let foldBias = styleFoldBias(state.opponentStyle) + pressure

        switch strength {
        case .premium, .strong:
            return PlayerAction(type: .call, amount: extraToCall)
        case .medium:
            return Double.random(in: 0...1) < foldBias * 0.45 ? .fold : PlayerAction(type: .call, amount: extraToCall)
        case .weak:
            return Double.random(in: 0...1) < min(foldBias, 0.92) ? .fold : PlayerAction(type: .call, amount: extraToCall)
        }
    }

    private func villainPostflopAction(actingFirst: Bool, state: GameHandState) -> PlayerAction {
        let villainSpot = DecisionSpot(
            heroCards: state.villainCards,
            communityCards: state.visibleBoard,
            potSize: state.potSize,
            effectiveStack: min(state.heroStack, state.villainStack),
            heroPosition: state.heroPosition == .button ? .bigBlind : .button,
            street: state.street,
            scenarioType: actingFirst ? .facingBet : .valueBet,
            difficulty: difficulty(for: state),
            amountToCall: 0,
            minimumRaiseTotal: nil
        )
        let strength = estimator.estimate(for: villainSpot)
        let boardTexture = boardTextureClassifier.profile(forBoard: state.visibleBoard)
        let betChance = villainBetChance(style: state.opponentStyle, strength: strength, boardTexture: boardTexture, actingFirst: actingFirst)

        if Double.random(in: 0...1) >= betChance {
            return .check
        }

        let multiplier = villainBetSizeMultiplier(style: state.opponentStyle, strength: strength, boardTexture: boardTexture)
        let rawBet = Int((Double(max(state.potSize, 4)) * multiplier).rounded())
        let amount = min(max(rawBet, 2), state.villainStack)
        return PlayerAction(type: .raise, amount: amount)
    }

    private func villainBetChance(
        style: SandboxAgentStyle,
        strength: HandStrengthTier,
        boardTexture: BoardTextureProfile,
        actingFirst: Bool
    ) -> Double {
        var chance: Double

        switch style {
        case .careful:
            chance = actingFirst ? 0.34 : 0.28
        case .balanced:
            chance = actingFirst ? 0.48 : 0.42
        case .splashy:
            chance = actingFirst ? 0.62 : 0.58
        }

        switch strength {
        case .premium:
            chance += 0.18
        case .strong:
            chance += 0.10
        case .medium:
            break
        case .weak:
            chance -= 0.12
        }

        if boardTexture.category == .wet {
            chance += 0.05
        }

        return min(max(chance, 0.08), 0.90)
    }

    private func villainBetSizeMultiplier(
        style: SandboxAgentStyle,
        strength: HandStrengthTier,
        boardTexture: BoardTextureProfile
    ) -> Double {
        var size: Double

        switch style {
        case .careful:
            size = 0.38
        case .balanced:
            size = 0.52
        case .splashy:
            size = 0.68
        }

        switch strength {
        case .premium:
            size += 0.14
        case .strong:
            size += 0.08
        case .medium:
            break
        case .weak:
            size -= 0.10
        }

        if boardTexture.category == .wet {
            size += 0.05
        }

        return min(max(size, 0.25), 0.95)
    }

    private func heroPromptWhenCheckedTo(on state: GameHandState) -> String {
        if state.street == .flop, state.preflopAggressor == .hero {
            return "Checked to you on the flop. Decide whether to c-bet."
        }

        if state.street == .turn || state.street == .river {
            return "Checked to you on the \(state.street.title.lowercased()). Check or value bet."
        }

        return "Checked to you. Check or bet."
    }

    private func legalActions(
        for street: Street,
        amountToCall: Int,
        currentContribution: Int,
        remainingStack: Int
    ) -> LegalActions {
        let minimumRaise = minimumRaiseTotal(forFacingAmount: amountToCall, currentContribution: currentContribution, stack: remainingStack)

        return LegalActions(
            canFold: amountToCall > 0,
            canCheck: amountToCall == 0,
            canCall: amountToCall > 0 && amountToCall <= remainingStack,
            canRaise: minimumRaise != nil,
            minimumRaiseTotal: minimumRaise
        )
    }

    private func minimumRaiseTotal(forFacingAmount amountToCall: Int, currentContribution: Int, stack: Int) -> Int? {
        if stack <= amountToCall {
            return nil
        }

        let minimumIncrement = max(amountToCall, bigBlind)
        let total = currentContribution + amountToCall + minimumIncrement
        return total <= currentContribution + stack ? total : nil
    }

    private func heroAction(for actionType: ActionType, in state: GameHandState) -> PlayerAction {
        switch actionType {
        case .fold:
            return .fold
        case .check:
            return .check
        case .call:
            return PlayerAction(type: .call, amount: state.amountToCall)
        case .raise:
            return PlayerAction(type: .raise, amount: state.minimumRaiseTotal ?? (state.heroCommittedThisStreet + state.heroStack))
        }
    }

    private func potSizeAfterHeroAction(_ action: PlayerAction, state: GameHandState) -> Int {
        switch action.type {
        case .fold, .check:
            return state.potSize
        case .call:
            return state.potSize + action.amount
        case .raise:
            return state.potSize + max(action.amount - state.heroCommittedThisStreet, 0)
        }
    }

    private func heroActsFirst(on street: Street, heroPosition: Position) -> Bool {
        switch street {
        case .preflop:
            return heroPosition == .button
        case .flop, .turn, .river:
            return heroPosition == .bigBlind
        }
    }

    private func nextStreet(after street: Street) -> Street? {
        switch street {
        case .preflop:
            return .flop
        case .flop:
            return .turn
        case .turn:
            return .river
        case .river:
            return nil
        }
    }

    private func board(for street: Street, runout: [Card]) -> [Card] {
        switch street {
        case .preflop:
            return []
        case .flop:
            return Array(runout.prefix(3))
        case .turn:
            return Array(runout.prefix(4))
        case .river:
            return Array(runout.prefix(5))
        }
    }

    private func handScore(cards: [Card], board: [Card]) -> Int {
        let spot = DecisionSpot(
            heroCards: cards,
            communityCards: board,
            potSize: 0,
            effectiveStack: 0,
            heroPosition: .button,
            street: .river,
            scenarioType: .bluffCatch,
            difficulty: .medium,
            amountToCall: 0,
            minimumRaiseTotal: nil
        )
        let tierScore: Int

        switch estimator.estimate(for: spot) {
        case .weak:
            tierScore = 1
        case .medium:
            tierScore = 2
        case .strong:
            tierScore = 3
        case .premium:
            tierScore = 4
        }

        let rankScore = cards.map(\.rank.rawValue).sorted().reversed().enumerated().reduce(0) { partial, pair in
            partial + (pair.element * (pair.offset == 0 ? 2 : 1))
        }

        return (tierScore * 100) + rankScore
    }

    private func defaultResultSummary(for endReason: RecordedHandEndReason) -> String {
        switch endReason {
        case .heroFolded:
            return "Hero folded."
        case .villainFolded:
            return "Villain folded."
        case .showdown:
            return "Showdown."
        case .handExpired:
            return "Hand ended in an unsupported branch."
        }
    }

    private func styleFoldBias(_ style: SandboxAgentStyle) -> Double {
        switch style {
        case .careful:
            return 0.48
        case .balanced:
            return 0.34
        case .splashy:
            return 0.22
        }
    }

    private func toppedUpStack(from stack: Int) -> Int {
        stack > 0 ? stack : defaultStack
    }

    private func fullDeck() -> [Card] {
        Suit.allCases.flatMap { suit in
            Rank.allCases.map { rank in
                Card(rank: rank, suit: suit)
            }
        }
    }
}
