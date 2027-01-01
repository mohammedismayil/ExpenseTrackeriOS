//
//  UserProfileStateView.swift
//  ExpenseTracker
//
//  Created by Mohammed Ismayil on 01/01/27.
//

import SwiftUI

struct UserProfile {
    var name: String
}

struct UserProfileStateView: View {
    @State var isLoading: Bool = false
    @State var isError: Bool = false
    @State var userProfile: UserProfile?
    var body: some View {
        Group {
            if isLoading {
                Text("Loading...")
            } else if isError {
                Text("Failed to load User")
            } else {
                Text(userProfile?.name ?? "")
            }
            if isError {
                Button("Retry"){
                    Task{
                        await fetchUser()
                    }
                }
            }
        }.task {
            await fetchUser()
        }
    }
    
    func fetchUser() async {
        isLoading = true
        do {
            try await  Task.sleep(for: .seconds(2))
            isError = false
            isLoading = false
            userProfile = UserProfile(name: "John")
        } catch {
            isLoading = false
            isError = true
        }
       
        
    }
}

#Preview {
    UserProfileStateView()
}
