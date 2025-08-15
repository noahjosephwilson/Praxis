//
//  FriendsPage.swift
//  Praxis
//
//  Created by Noah Wilson on 8/15/25.
//

import SwiftUI

struct FriendsPage: View {
    let activeFriends: Int

    var body: some View {
        List {
            Section("Active Now") {
                Text("\(activeFriends) friends are active")
            }
            Section("Friends") {
                // TODO: populate with real data
                ForEach(0..<10, id: \.self) { i in
                    HStack {
                        Circle().fill(Color.gray.opacity(0.3)).frame(width: 28, height: 28)
                        Text("Friend \(i + 1)")
                        Spacer()
                        if i < activeFriends { Text("• Active").foregroundColor(.green) }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Friends")
        .navigationBarTitleDisplayMode(.inline)
        .tint(.black)
    }
}
