import Foundation

enum SandboxAgentStyle: String, CaseIterable, Codable, Equatable {
    case careful
    case balanced
    case splashy

    var title: String {
        switch self {
        case .careful:
            return "Careful Agent"
        case .balanced:
            return "Balanced Agent"
        case .splashy:
            return "Splashy Agent"
        }
    }

    var shortDescription: String {
        switch self {
        case .careful:
            return "Leans toward smaller pots and more folds."
        case .balanced:
            return "Alternates between checking, betting, and calling at a moderate rate."
        case .splashy:
            return "Applies more pressure and takes more volatile lines."
        }
    }
}

enum RecordedHandActor: String, Codable, Equatable {
    case hero
    case villain
    case system

    var title: String {
        switch self {
        case .hero:
            return "Hero"
        case .villain:
            return "Villain"
        case .system:
            return "System"
        }
    }
}

enum RecordedHandEndReason: String, Codable, Equatable {
    case heroFolded
    case villainFolded
    case showdown
    case handExpired

    var title: String {
        switch self {
        case .heroFolded:
            return "Hero folded"
        case .villainFolded:
            return "Villain folded"
        case .showdown:
            return "Showdown"
        case .handExpired:
            return "Hand expired"
        }
    }
}

struct RecordedHandActionEvent: Identifiable, Codable, Equatable {
    let id: UUID
    let actor: RecordedHandActor
    let street: Street
    let action: PlayerAction
    let potSizeAfterAction: Int
    let note: String?

    init(
        id: UUID = UUID(),
        actor: RecordedHandActor,
        street: Street,
        action: PlayerAction,
        potSizeAfterAction: Int,
        note: String? = nil
    ) {
        self.id = id
        self.actor = actor
        self.street = street
        self.action = action
        self.potSizeAfterAction = potSizeAfterAction
        self.note = note
    }
}

struct RecordedHeroDecisionPoint: Identifiable, Codable, Equatable {
    let id: UUID
    let recordedHandID: UUID
    let decisionIndex: Int
    let spot: DecisionSpot
    let selectedAction: PlayerAction
    let street: Street
    let actionOrderIndex: Int
    let timestamp: Date

    init(
        id: UUID = UUID(),
        recordedHandID: UUID,
        decisionIndex: Int,
        spot: DecisionSpot,
        selectedAction: PlayerAction,
        street: Street,
        actionOrderIndex: Int,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.recordedHandID = recordedHandID
        self.decisionIndex = decisionIndex
        self.spot = spot
        self.selectedAction = selectedAction
        self.street = street
        self.actionOrderIndex = actionOrderIndex
        self.timestamp = timestamp
    }
}

struct RecordedHand: Identifiable, Codable, Equatable {
    let id: UUID
    let createdAt: Date
    let completedAt: Date
    let heroCards: [Card]
    let villainCards: [Card]
    let boardRunout: [Card]
    let heroPosition: Position
    let opponentStyle: SandboxAgentStyle
    let startingStack: Int
    let finalPotSize: Int
    let endReason: RecordedHandEndReason
    let resultSummary: String
    let actions: [RecordedHandActionEvent]
    let heroDecisionPoints: [RecordedHeroDecisionPoint]

    init(
        id: UUID = UUID(),
        createdAt: Date,
        completedAt: Date = Date(),
        heroCards: [Card],
        villainCards: [Card],
        boardRunout: [Card],
        heroPosition: Position,
        opponentStyle: SandboxAgentStyle,
        startingStack: Int,
        finalPotSize: Int,
        endReason: RecordedHandEndReason,
        resultSummary: String,
        actions: [RecordedHandActionEvent],
        heroDecisionPoints: [RecordedHeroDecisionPoint] = []
    ) {
        self.id = id
        self.createdAt = createdAt
        self.completedAt = completedAt
        self.heroCards = heroCards
        self.villainCards = villainCards
        self.boardRunout = boardRunout
        self.heroPosition = heroPosition
        self.opponentStyle = opponentStyle
        self.startingStack = startingStack
        self.finalPotSize = finalPotSize
        self.endReason = endReason
        self.resultSummary = resultSummary
        self.actions = actions
        self.heroDecisionPoints = heroDecisionPoints
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case createdAt
        case completedAt
        case heroCards
        case villainCards
        case boardRunout
        case heroPosition
        case opponentStyle
        case startingStack
        case finalPotSize
        case endReason
        case resultSummary
        case actions
        case heroDecisionPoints
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        completedAt = try container.decode(Date.self, forKey: .completedAt)
        heroCards = try container.decode([Card].self, forKey: .heroCards)
        villainCards = try container.decode([Card].self, forKey: .villainCards)
        boardRunout = try container.decode([Card].self, forKey: .boardRunout)
        heroPosition = try container.decode(Position.self, forKey: .heroPosition)
        opponentStyle = try container.decode(SandboxAgentStyle.self, forKey: .opponentStyle)
        startingStack = try container.decode(Int.self, forKey: .startingStack)
        finalPotSize = try container.decode(Int.self, forKey: .finalPotSize)
        endReason = try container.decode(RecordedHandEndReason.self, forKey: .endReason)
        resultSummary = try container.decode(String.self, forKey: .resultSummary)
        actions = try container.decode([RecordedHandActionEvent].self, forKey: .actions)
        heroDecisionPoints = try container.decodeIfPresent([RecordedHeroDecisionPoint].self, forKey: .heroDecisionPoints) ?? []
    }

    var coachUploadRequest: CoachHandUploadRequest {
        CoachHandUploadRequest(
            createdAt: completedAt,
            hand: self
        )
    }
}

struct GameHandState: Equatable {
    let id: UUID
    let createdAt: Date
    let heroCards: [Card]
    let villainCards: [Card]
    let boardRunout: [Card]
    let heroPosition: Position
    let opponentStyle: SandboxAgentStyle
    let startingStack: Int
    let heroStack: Int
    let villainStack: Int
    let street: Street
    let visibleBoard: [Card]
    let potSize: Int
    let effectiveStack: Int
    let amountToCall: Int
    let minimumRaiseTotal: Int?
    let actions: [RecordedHandActionEvent]
    let heroDecisionPoints: [RecordedHeroDecisionPoint]
    let legalActions: LegalActions
    let prompt: String
    let isComplete: Bool
    let resultSummary: String?
    let endReason: RecordedHandEndReason?
    let heroStackDelta: Int?
    let villainStackDelta: Int?
    let preflopAggressor: RecordedHandActor?
    let heroCommittedThisStreet: Int
    let villainCommittedThisStreet: Int

    var canAct: Bool {
        !isComplete
    }

    func asRecordedHand() -> RecordedHand? {
        guard let resultSummary, let endReason else {
            return nil
        }

        return RecordedHand(
            id: id,
            createdAt: createdAt,
            heroCards: heroCards,
            villainCards: villainCards,
            boardRunout: boardRunout,
            heroPosition: heroPosition,
            opponentStyle: opponentStyle,
            startingStack: startingStack,
            finalPotSize: potSize,
            endReason: endReason,
            resultSummary: resultSummary,
            actions: actions,
            heroDecisionPoints: heroDecisionPoints
        )
    }
}

struct GameSessionState: Equatable {
    let sessionID: UUID
    let handNumber: Int
    let smallBlind: Int
    let bigBlind: Int
    let heroStack: Int
    let villainStack: Int
    let heroPosition: Position
    let currentHandState: GameHandState

    var blindsSummary: String {
        "\(smallBlind)/\(bigBlind)"
    }

    var isHandComplete: Bool {
        currentHandState.isComplete
    }

    var stackDeltaSummary: Int {
        heroStack - currentHandState.startingStack
    }
}
