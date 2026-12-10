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
//                fetchData()
            }
            Button(CarWidgetDataProvider.isLoggedIn() ? "Logout" : "Login") {
                CarWidgetDataProvider.loginAction()
                WidgetCenter.shared.reloadAllTimelines()
            }
            Button("Switch User") {
                CarWidgetDataProvider.switchUser()
            }
        }.task {
            await sendableDemo()
        }
        
    }
    
    
    func sendableDemo() async {
//        let demo = SendableDemo()
//        await demo.testNormalClass()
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
            let maximumCount: Int = 2
            var nextIndex: Int = 0
            for url in urls {
                list.append(Data())
            }
            for index in 0..<maximumCount {
                nextIndex += 1
                group.addTask {
                   
                    let data = try await URLSession.shared.data(from: urls[index])
                    return (index,data.0)
                }
            }
            while let result = try await group.next() {
                try Task.checkCancellation()
                list[result.0] = result.1
                
                if nextIndex < urls.count {
                    let index = nextIndex
                    nextIndex += 1
                    
                    group.addTask {
                        let data = try await URLSession.shared.data(from: urls[index])
                        return (index,data.0)
                    }
                }
                
                
            }
            return list
        }
    }
    
    
    func demoTaskGroup() async {
        let totalTasks = 10
        await withTaskGroup(of: (Int, String).self) { group in
            var nextIndex = 0
            for i in 0..<2 {
                group.addTask {
                    nextIndex += 1
                    let data = await getUser(id: i)
                    return (i,data)
                }
            }
            while let result = await group.next() {
                print("Getting next for user \(result.0)")
                if nextIndex < totalTasks {
                    group.addTask {
                        let index = nextIndex
                        nextIndex += 1
                        let data = await getUser(id: index)
                        return (index,data)
                    }
                }
            }
        }
    }
    
    func getUser(id: Int) async -> String {
        print("Asked Returning user of \(id)")
        try? await Task.sleep(for: .seconds(1))
        print("Returning user of \(id)")
        return "User \(id)"
    }
    
    func getUserWithThrow(id: Int) async throws -> String {
        print("Asked Returning user of \(id)")
        try? await Task.sleep(for: .seconds(1))
        print("Returning user of \(id)")
        return "User \(id)"
    }
    
    func demoThrowingTaskGroup() async {
        let totalTasks = 100
        await withThrowingTaskGroup(of: (Int, String).self) { group in
            var nextIndex = 0
            for i in 0..<10 {
                nextIndex += 1
                group.addTask {
                    let user = try await getUserWithThrow(id: i)
                    return (i,user)
                }
            }
            
            while let result = try? await group.next() {
                print("Getting next for user \(result.0)")
                let index = nextIndex
                nextIndex += 1
                if nextIndex < totalTasks {
                    group.addTask {
                        let data = try await getUserWithThrow(id: index)
                        return (index,data)
                    }
                }
            }
        }
    }
}

#Preview {
    TaskGroupExampleView()
}
