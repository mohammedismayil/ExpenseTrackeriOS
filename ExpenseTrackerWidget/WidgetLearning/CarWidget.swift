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
        Text(entry.selectedCar?.name ?? "").containerBackground(.blue, for: .widget)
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
        Timeline(entries: [Entry(date: .now, selectedCar: configuration.car ?? nil)], policy: .never)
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

    let cars = [
        CarEntity(id: "1", name: "Classic 350"),
        CarEntity(id: "2", name: "Hyundai i20"),
        CarEntity(id: "3", name: "Tesla Model 3")
    ]

    func entities(for identifiers: [String]) async throws -> [CarEntity] {
        cars.filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [CarEntity] {
        cars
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
