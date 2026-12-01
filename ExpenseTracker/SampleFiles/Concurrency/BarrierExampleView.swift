//
//  BarrierExampleView.swift
//  ExpenseTracker
//
//  Created by Mohammed Ismayil on 26/11/26.
//

import SwiftUI

struct BarrierExampleView: View {
    var body: some View {
        Text("Barrier")
            .onAppear {
//                testBarrier()
                testSemaphore()
            }
    }
    
    
    func testBarrier() {
        
        var users: [Int] = []
        
        let queue: DispatchQueue = DispatchQueue(label: "barrier", attributes: .concurrent)
        
        for i in 0..<100 {
            // this will crash since multiple objects try to append at same time
//            queue.async {
//                users.append(i)
//            }
            
            addUser(user: i)
            
            queue.sync {
                print("Users count:", users.count)
            }
        }
        
        func addUser(user: Int) {
            queue.async(flags: .barrier) {
                users.append(user)
            }
        }
        
        func getUsers() -> [Int] {
            queue.sync {
                return users
            }
        }
    }
    
    func testSemaphore() {
        let semaphore = DispatchSemaphore(value: 2)
        for i in 0..<100 {
            DispatchQueue.global().async {
                semaphore.wait()
                print("Task \(i) started")
                Thread.sleep(forTimeInterval: 1)
                semaphore.signal()
                print("Task \(i) ended")
                
            }
        }
        
    }
}

#Preview {
    BarrierExampleView()
}
