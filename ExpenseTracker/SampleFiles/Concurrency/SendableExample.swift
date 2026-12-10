//
//  SendableExample.swift
//  ExpenseTracker
//
//  Created by Mohammed Ismayil on 09/12/26.
//

import Foundation
import SwiftUI
import Combine

//class UnSafeCounter {
//    var count = 0
//}

actor UnSafeCounter {
    var count = 0
}

actor SafeCounter {
    var count = 0
    
    func increment() {
        count += 1
    }
    
    func getCount() -> Int {
        return count
    }
}

struct SendableExampleView: View {
    
    @StateObject var viewModel: SendableExampleViewModel = SendableExampleViewModel()
    
    var body: some View {
        Text("Unsafe value \(viewModel.unSafeCount)")
        Button("Start Unsafe") {
            Task {
                await viewModel.runUnSafeCounter()
            }
        }
        Text("Safe value \(viewModel.safeCount)")
        Button("Start Safe") {
            Task {
                await viewModel.runSafeCounter()
            }
        }
    }
}

class SendableExampleViewModel: ObservableObject {
    
    @Published var safeCount: Int = 0
    @Published var unSafeCount: Int = 0
    
    
    func runSafeCounter() async {
        let counter = SafeCounter()
        await withTaskGroup(of: Void.self) { group in
            for i in 0..<10000 {
                group.addTask {
                    await counter.increment()
                }
            }
        }
        safeCount = await counter.count
    }
    
    func runUnSafeCounter() async {
        var counter = UnSafeCounter()
        await withTaskGroup(of: Void.self) { group in
            for i in 0..<10000 {
                group.addTask {
                    counter.count += 1
                }
            }
        }
        unSafeCount = counter.count
    }
}
