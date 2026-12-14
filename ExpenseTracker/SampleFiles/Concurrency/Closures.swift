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
                testMethods()
            }
    }
    
    
    func getUserDataByCompletion(completion: @escaping (String) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now()+1) {
            completion("User1")
        }
    }
    
    
    func testMethods() {
        getUserDataByCompletion { user in
            print(user)
        }
    }
}

#Preview {
    ClosuresView()
}
