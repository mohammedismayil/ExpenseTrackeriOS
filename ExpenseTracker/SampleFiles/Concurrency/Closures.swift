//
//  Closures.swift
//  ExpenseTracker
//
//  Created by Mohammed Ismayil on 14/12/26.
//

import SwiftUI

struct ClosuresView: View {
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
            .onAppear {
                Task {
                    await testMethods()
                }
                
            }
    }
    
    
    func getUserDataByCompletion(completion: @escaping (String) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now()+1) {
            completion("User1")
        }
    }
    
    
    func getUserDataByAsyncCompletion() async -> String {
        await withCheckedContinuation { continuation in
            getUserDataByCompletion { user in
                continuation.resume(returning: user)
            }
        }
    }
    
    
    func testMethods() async {
//        getUserDataByCompletion { user in
//            print(user)
//        }
        
        let user = await getUserDataByAsyncCompletion()
        print(user)
    }
}

#Preview {
    ClosuresView()
}
