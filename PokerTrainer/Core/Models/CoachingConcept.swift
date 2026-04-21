import Foundation

enum CoachingHandRole: String, Codable {
    case premiumValue
    case strongValue
    case marginalShowdown
    case speculativeContinue
    case drawDrivenContinue
    case bluffCatcher
    case air

    var title: String {
        switch self {
        case .premiumValue:
            return "Premium value"
        case .strongValue:
            return "Strong value"
        case .marginalShowdown:
            return "Marginal showdown value"
        case .speculativeContinue:
            return "Speculative continue"
        case .drawDrivenContinue:
            return "Draw-driven continue"
        case .bluffCatcher:
            return "Bluff-catcher"
        case .air:
            return "Air / low showdown value"
        }
    }

    var shortDescription: String {
        switch self {
        case .premiumValue:
            return "Hand can usually push for clear value in this toy model."
        case .strongValue:
            return "Hand is ahead often enough to keep value in mind."
        case .marginalShowdown:
            return "Hand has some showdown value but dislikes huge pots."
        case .speculativeContinue:
            return "Continue mostly because of flexibility, not raw strength."
        case .drawDrivenContinue:
            return "Continue is driven more by draw potential than made-hand quality."
        case .bluffCatcher:
            return "Main job is to pick off bluffs at the right price."
        case .air:
            return "Very little showdown value in the current heuristic."
        }
    }
}

enum CoachingDecisionTheme: String, Codable {
    case valuePressure
    case leveragePressure
    case priceDrivenContinue
    case potControl
    case bluffCatchDiscipline
    case preflopDefense
    case disciplinedRelease

    var title: String {
        switch self {
        case .valuePressure:
            return "Value pressure"
        case .leveragePressure:
            return "Leverage pressure"
        case .priceDrivenContinue:
            return "Price-driven continue"
        case .potControl:
            return "Pot control"
        case .bluffCatchDiscipline:
            return "Bluff-catch discipline"
        case .preflopDefense:
            return "Preflop defense"
        case .disciplinedRelease:
            return "Disciplined release"
        }
    }

    var shortDescription: String {
        switch self {
        case .valuePressure:
            return "Press value while weaker hands and draws can still continue."
        case .leveragePressure:
            return "Use fold equity and pressure more than showdown strength."
        case .priceDrivenContinue:
            return "Continue because the price and hand role line up."
        case .potControl:
            return "Keep the pot manageable with medium-strength holdings."
        case .bluffCatchDiscipline:
            return "Continue only when the price justifies bluff-catching."
        case .preflopDefense:
            return "Treat this as a continue candidate versus preflop pressure."
        case .disciplinedRelease:
            return "Avoid forcing action with low-quality continues."
        }
    }
}

struct CoachingConceptSnapshot: Equatable, Codable {
    let handRole: CoachingHandRole
    let decisionTheme: CoachingDecisionTheme
    let planHint: String
    let caution: String?

    static let legacyDefault = CoachingConceptSnapshot(
        handRole: .marginalShowdown,
        decisionTheme: .potControl,
        planHint: "",
        caution: nil
    )
}
