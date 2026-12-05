import XCTest
@testable import ExpenseTracker

final class ExpenseTrackerTests: XCTestCase {

    
    func testInitialTotalExpenseIs1000WhenNoValueExists() {
            let defaults = UserDefaults(suiteName: "group.ismayil.expensetracker")
            defaults?.removeObject(forKey: "totalexpense")

            let viewModel = ExpenseViewModel()

            XCTAssertEqual(viewModel.totalExpense, 1000)
        }
}
