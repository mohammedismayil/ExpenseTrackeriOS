import XCTest
@testable import ExpenseTracker

final class ExpenseTrackerTests: XCTestCase {

    
    func testInitialTotalExpenseIs1000WhenNoValueExists() {
            let defaults = UserDefaults(suiteName: "group.ismayil.expensetracker")
            defaults?.removeObject(forKey: "totalexpense")

            let viewModel = ExpenseViewModel()

            XCTAssertEqual(viewModel.totalExpense, 1000)
        }
    
    func testAddExpense() {
        let defaults = UserDefaults(suiteName: "group.ismayil.expensetracker")
        defaults?.removeObject(forKey: "totalexpense")
        
        let viewModel = ExpenseViewModel()
        
        viewModel.addExpense(expense: 500)
        XCTAssertEqual(viewModel.totalExpense, 1500)
    }
    
    
    func testExpenseIsPersisted() {
        
        let defaults = UserDefaults(suiteName: "group.ismayil.expensetracker")
        defaults?.removeObject(forKey: "totalexpense")
        
        let viewModel = ExpenseViewModel()
        
        viewModel.addExpense(expense: 500)
        
        let newViewModel = ExpenseViewModel()
        
        XCTAssertEqual(1500, newViewModel.totalExpense)
    }
}
