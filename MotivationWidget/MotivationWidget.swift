//
//  MotivationWidget.swift
//  MotivationWidget
//
//  Created by Sinthusan Thangarajah on 9/17/25
//

import WidgetKit
import SwiftUI

struct MotivationWidgetEntry: TimelineEntry {
	let date: Date
	let quote: String
}

struct MotivationWidgetProvider: TimelineProvider {
	func placeholder(in context: Context) -> MotivationWidgetEntry {
		MotivationWidgetEntry(date: Date(), quote: "Stay motivated!")
	}

	func getSnapshot(in context: Context, completion: @escaping (MotivationWidgetEntry) -> Void) {
		completion(MotivationWidgetEntry(date: Date(), quote: randomQuote()))
	}

	func getTimeline(in context: Context, completion: @escaping (Timeline<MotivationWidgetEntry>) -> Void) {
		var entries: [MotivationWidgetEntry] = []
		let currentDate = Date()
		// Create timeline entries for the next 24 hours, updating every hour
		for hourOffset in 0..<24 {
			if let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate) {
				let entry = MotivationWidgetEntry(date: entryDate, quote: randomQuote())
				entries.append(entry)
			}
		}
		let timeline = Timeline(entries: entries, policy: .atEnd)
		completion(timeline)
	}

	func randomQuote() -> String {
		if let url = Bundle.main.url(forResource: "quotes", withExtension: "json"),
		   let data = try? Data(contentsOf: url),
		   let decoded = try? JSONDecoder().decode([String].self, from: data) {
			return decoded.randomElement() ?? "Keep going!"
		}
		return "Stay strong!"
	}
}

struct MotivationWidgetEntryView: View {
	var entry: MotivationWidgetProvider.Entry

	@Environment(\.colorScheme) var colorScheme
	@Environment(\.widgetFamily) var family

	var body: some View {
		switch family {
		case .systemSmall, .systemMedium, .systemLarge:
			ZStack {
				Text(entry.quote)
					.font(.custom("OpenSans-Light", size: 16))
					.foregroundColor(colorScheme == .dark ? .white : .black)
					.multilineTextAlignment(.center)
					.padding()
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity)
			.containerBackground(for: .widget) {
				colorScheme == .dark ? Color.black : Color.white
			}
		case .accessoryCircular:
			ZStack {
				Text(truncatedQuote(length: 8))
					.font(.custom("OpenSans-Medium", size: 12))
					.foregroundColor(colorScheme == .dark ? .white : .black)
					.multilineTextAlignment(.center)
			}
			.containerBackground(for: .widget) {
				colorScheme == .dark ? Color.black : Color.white
			}
		case .accessoryRectangular:
			VStack {
				Text(entry.quote)
					.font(.custom("OpenSans-Medium", size: 12))
					.foregroundColor(colorScheme == .dark ? .white : .black)
					.multilineTextAlignment(.leading)
					.lineLimit(2)
					.frame(maxWidth: 120, alignment: .leading)
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
			.containerBackground(for: .widget) {
				colorScheme == .dark ? Color.black : Color.white
			}

		case .accessoryInline:
			VStack {
				Text(truncatedQuote(length: 30))
					.font(.custom("OpenSans-Medium", size: 12))
					.foregroundColor(colorScheme == .dark ? .white : .black)
					.multilineTextAlignment(.leading)
					.lineLimit(1)
					.frame(maxWidth: 120, alignment: .leading)
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
			.containerBackground(for: .widget) {
				colorScheme == .dark ? Color.black : Color.white
			}
		@unknown default:
			EmptyView()
		}
	}

	// Helper to truncate quotes for smaller widget families
	private func truncatedQuote(length: Int) -> String {
		if entry.quote.count > length {
			let idx = entry.quote.index(entry.quote.startIndex, offsetBy: length)
			return String(entry.quote[..<idx]) + "…"
		} else {
			return entry.quote
		}
	}
}

@main
struct MotivationWidget: Widget {
	let kind: String = "MotivationWidget"

	var body: some WidgetConfiguration {
		StaticConfiguration(kind: kind, provider: MotivationWidgetProvider()) { entry in
			MotivationWidgetEntryView(entry: entry)
		}
		.configurationDisplayName("Motivation Widget")
		.description("Shows random motivational quotes every hour.")
		.supportedFamilies([
			.systemSmall,
			.systemMedium,
			.systemLarge,
			.accessoryCircular,
			.accessoryRectangular,
			.accessoryInline
		])
	}
}
