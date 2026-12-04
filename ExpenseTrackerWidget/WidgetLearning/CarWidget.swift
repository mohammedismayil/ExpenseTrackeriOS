//
//  CarWidget.swift
//  ExpenseTracker
//
//  Created by Mohammed Ismayil on 04/12/26.
//

import Foundation
import SwiftUI
import WidgetKit
import Intents
import AppIntents


struct CarWidgetView: View {
    let entry: CarWidgetTimeLineEntry
    var body: some View {
        Group {
            if entry.selectedCar != nil {
                Text(entry.selectedCar?.name ?? "").containerBackground(.blue, for: .widget)
            } else {
                Text("Not logged in").containerBackground(.black, for: .widget)
            }
        }
        
    }
}

struct CarWidget: Widget {
    let kind = "CarWidget"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: CarWidgetIntent.self, provider: CarWidgetIntentTimeLineProvider()) { entry in
            CarWidgetView(entry: entry)
        }
    }
}

struct CarWidgetTimeLineEntry: TimelineEntry {
    let date: Date
    
    var selectedCar: CarEntity?
}

struct CarWidgetIntentTimeLineProvider: AppIntentTimelineProvider {

    
    typealias Entry = CarWidgetTimeLineEntry
    
    typealias Intent = CarWidgetIntent
    

    func placeholder(in context: Context) -> CarWidgetTimeLineEntry {
        Entry(date: .now, selectedCar: .init(id: "1", name: "Toyoto"))
    }
    
    func snapshot(for configuration: CarWidgetIntent, in context: Context) async -> CarWidgetTimeLineEntry {
        Entry(date: .now, selectedCar: .init(id: "1", name: "Toyoto"))
    }
    
    func timeline(for configuration: CarWidgetIntent, in context: Context) async -> Timeline<CarWidgetTimeLineEntry> {
        let userDefaults = UserDefaults(
            suiteName: "group.ismayil.expensetracker"
        )

        if let id = userDefaults?.string(forKey: "selectedUserId") {
            let cars = CarQuery.cars(for: id)
            return Timeline(entries: [Entry(date: .now, selectedCar: configuration.car ?? cars.first)], policy: .never)
        }
        
        return Timeline(entries: [Entry(date: .now, selectedCar: nil)], policy: .never)
        
    }
    
}
struct CarWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Car Widget"
    static var description = IntentDescription("Configure your car widget.")

    @Parameter(title: "Car")
    var car: CarEntity?

    init() {
        self.car = nil
    }
}
struct CarWidgetModel : Codable {
    var id: String
    var name: String
}

struct CarQuery: EntityQuery {

    func entities(for identifiers: [String]) async throws -> [CarEntity] {
        let cars = availableCars()

        return cars.filter {
            identifiers.contains($0.id)
        }
    }

    func suggestedEntities() async throws -> [CarEntity] {
        availableCars()
    }

    private func availableCars() -> [CarEntity] {
        let userDefaults = UserDefaults(
            suiteName: "group.ismayil.expensetracker"
        )

        if userDefaults?.string(forKey: "selectedUserId") == "1" {
            return [
                CarEntity(id: "1", name: "Ford Fiesta"),
                CarEntity(id: "2", name: "Hyundai i20"),
                CarEntity(id: "3", name: "Tesla Model 3")
            ]
        }

        return [
            CarEntity(id: "4", name: "Mahindra 3XO"),
            CarEntity(id: "5", name: "Maruti Swift"),
            CarEntity(id: "6", name: "Tata Punch")
        ]
    }
    
    static func cars(for userId: String) -> [CarEntity] {
            switch userId {
            case "1":
                return [
                    CarEntity(id: "1", name: "Ford Fiesta"),
                    CarEntity(id: "2", name: "Hyundai i20"),
                    CarEntity(id: "3", name: "Tesla Model 3")
                ]
            case "2":
                return [
                    CarEntity(id: "4", name: "Mahindra 3XO"),
                    CarEntity(id: "5", name: "Maruti Swift"),
                    CarEntity(id: "6", name: "Tata Punch")
                ]
            default:
                return []
            }
        }
}
struct CarEntity: AppEntity {
    var id: String
    var name: String

    static var typeDisplayRepresentation = TypeDisplayRepresentation(
        name: "Car"
    )

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    static var defaultQuery = CarQuery()
}

class CarWidgetDataProvider {
    static func isLoggedIn() -> Bool {
        let userDefaults = UserDefaults(
            suiteName: "group.ismayil.expensetracker"
        )
        if let _ = userDefaults?.string(forKey: "selectedUserId") {
            return true
        }
        return false
    }
    
    static func loginAction() {
        let userDefaults = UserDefaults(
            suiteName: "group.ismayil.expensetracker"
        )
        if let _ = userDefaults?.string(forKey: "selectedUserId") {
            userDefaults?.set(nil, forKey: "selectedUserId")
        } else {
            userDefaults?.set("1", forKey: "selectedUserId")
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    static func switchUser() {
        let userDefaults = UserDefaults(
            suiteName: "group.ismayil.expensetracker"
        )
        if let userId = userDefaults?.string(forKey: "selectedUserId") {
            if userId == "1" {
                userDefaults?.set("2", forKey: "selectedUserId")
            } else {
                userDefaults?.set("1", forKey: "selectedUserId")
            }
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
