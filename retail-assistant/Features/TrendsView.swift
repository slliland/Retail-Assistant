//
//  TrendsView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import SwiftUI

struct TrendsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trends").font(.title2).bold()
            Text("Time-series and numeric trend queries.")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
        .navigationTitle("Trends")
    }
}
