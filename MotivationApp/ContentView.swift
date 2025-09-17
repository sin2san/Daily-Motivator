//
//  ContentView.swift
//  MotivationApp
//
//  Created by Sinthusan Thangarajah on 9/17/25.
//

import SwiftUI

struct ContentView: View {
	@StateObject var manager = QuotesManager()
	@State private var currentQuote: String = ""

	var body: some View {
		NavigationView {
			VStack(spacing: 20) {
				Text(currentQuote)
					.font(.title2)
					.multilineTextAlignment(.center)
					.padding()

				Button("Next Quote") {
					currentQuote = manager.nextQuote()
				}
				.buttonStyle(.borderedProminent)
			}
			.padding()
			.navigationTitle("Motivator")
			.onAppear { currentQuote = manager.nextQuote() }
		}
	}
}
