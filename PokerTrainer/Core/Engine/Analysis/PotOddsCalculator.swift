import Foundation

struct PotOddsCalculator {
    func calculate(amountToCall: Int, potSize: Int) -> Double {
        guard amountToCall > 0 else {
            return 0
        }

        let totalPotAfterCall = Double(potSize + amountToCall)
        guard totalPotAfterCall > 0 else {
            return 0
        }

        return Double(amountToCall) / totalPotAfterCall
    }
}
