//
//  TaskGroupExampleView.swift
//  ExpenseTracker
//
//  Created by Mohammed Ismayil on 03/12/26.
//

import SwiftUI
import WidgetKit

struct TaskGroupExampleView: View {
    var body: some View {
        VStack {
            Text("TaskGroupExampleView").onAppear {
                WidgetCenter.shared.reloadAllTimelines()
                fetchData()
            }
            Button(CarWidgetDataProvider.isLoggedIn() ? "Logout" : "Login") {
                CarWidgetDataProvider.loginAction()
                WidgetCenter.shared.reloadAllTimelines()
            }
            Button("Switch User") {
                CarWidgetDataProvider.switchUser()
            }
        }
        
    }
    
    func fetchData() {
        let urls = [
            URL(string: "https://www.apple.com")!,
            URL(string: "https://www.google.com")!,
            URL(string: "https://www.github.com")!,
            URL(string: "https://www.microsoft.com")!
        ]
        
        for url in urls {
            Task {
                let data = try await URLSession.shared.data(from: url)
                print(url,data.0)
            }
        }
    }
    
    func fetchDataOptimised() async {
        let urls = [
            URL(string: "https://www.apple.com")!,
            URL(string: "https://www.google.com")!,
            URL(string: "https://www.github.com")!,
            URL(string: "https://www.microsoft.com")!
        ]
        
        do  {
            let data = try await downloadAll(urls: urls)
        } catch {
            print(error)
        }
        
    }
    
    func downloadAll(urls: [URL]) async throws -> [Data] {
        return try await withThrowingTaskGroup(of: (Int,Data).self) { group in
            var list: [Data] = []
            
            for url in urls {
                list.append(Data())
            }
            for (index,url) in urls.enumerated() {
                group.addTask {
                    let data = try await URLSession.shared.data(from: url)
                    return (index,data.0)
                }
            }
            while let result = try await group.next() {
                list[result.0] = result.1
            }
            return list
        }
    }
}

#Preview {
    TaskGroupExampleView()
}
