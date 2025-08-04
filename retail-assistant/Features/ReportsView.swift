//
//  ReportsView.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/2/25.
//

import SwiftUI

struct ReportsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Reports").font(.title2).bold()
            Text("Questions run against the reports corpus.")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
        .navigationTitle("Reports")
    }
}
