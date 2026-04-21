import Combine
import Foundation

@MainActor
final class StrategyProfileEditorViewModel: ObservableObject {
    @Published var name: String
    @Published var preflopTightness: Double
    @Published var flopAggression: Double
    @Published var turnAggression: Double
    @Published var riverAggression: Double
    @Published var bluffTendency: Double
    @Published var callDownTendency: Double
    @Published var wetBoardCaution: Double
    @Published var bluffCatchTendency: Double
    @Published var raiseSizingStyle: RaiseSizingStyle
    @Published private(set) var errorMessage: String?

    private let store: StrategyProfileStoring
    private let profileID: UUID
    private let createdAt: Date

    init(
        store: StrategyProfileStoring = StrategyProfileStore(),
        profile: UserStrategyProfile? = nil
    ) {
        let existingProfile = profile ?? UserStrategyProfile(
            name: "",
            parameters: .default
        )

        self.store = store
        self.profileID = existingProfile.id
        self.createdAt = existingProfile.createdAt
        self.name = existingProfile.name
        self.preflopTightness = existingProfile.parameters.preflopTightness
        self.flopAggression = existingProfile.parameters.flopAggression
        self.turnAggression = existingProfile.parameters.turnAggression
        self.riverAggression = existingProfile.parameters.riverAggression
        self.bluffTendency = existingProfile.parameters.bluffTendency
        self.callDownTendency = existingProfile.parameters.callDownTendency
        self.wetBoardCaution = existingProfile.parameters.wetBoardCaution
        self.bluffCatchTendency = existingProfile.parameters.bluffCatchTendency
        self.raiseSizingStyle = existingProfile.parameters.raiseSizingStyle
    }

    var screenTitle: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "New Profile" : "Edit Profile"
    }

    func save() -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = "Profile name is required."
            return false
        }

        let profile = UserStrategyProfile(
            id: profileID,
            name: trimmedName,
            parameters: StrategyParameterSet(
                preflopTightness: preflopTightness,
                flopAggression: flopAggression,
                turnAggression: turnAggression,
                riverAggression: riverAggression,
                bluffTendency: bluffTendency,
                callDownTendency: callDownTendency,
                wetBoardCaution: wetBoardCaution,
                bluffCatchTendency: bluffCatchTendency,
                raiseSizingStyle: raiseSizingStyle
            ),
            createdAt: createdAt,
            updatedAt: Date()
        )

        do {
            try store.save(profile: profile)
            errorMessage = nil
            name = trimmedName
            return true
        } catch {
            errorMessage = "Strategy profile could not be saved."
            return false
        }
    }
}
