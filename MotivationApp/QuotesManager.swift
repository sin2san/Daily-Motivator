//
//  QuotesManager.swift
//  MotivationApp
//
//  Created by Sinthusan Thangarajah on 9/17/25.
//

import Foundation
import SwiftUI
import Combine

final class QuotesManager: ObservableObject {
	@Published var quotes: [String] = []
	@Published private(set) var usedQuotes: [String] = []

	init() {
		loadQuotes()
	}

	func loadQuotes() {
		// Load built-in quotes from JSON
		if let url = Bundle.main.url(forResource: "quotes", withExtension: "json"),
		   let data = try? Data(contentsOf: url),
		   let decoded = try? JSONDecoder().decode([String].self, from: data) {
			quotes = decoded
		}

		shuffleQuotes()
	}

	func shuffleQuotes() {
		usedQuotes = quotes.shuffled()
	}

	func nextQuote() -> String {
		if usedQuotes.isEmpty { shuffleQuotes() }
		return usedQuotes.removeFirst()
	}
}
