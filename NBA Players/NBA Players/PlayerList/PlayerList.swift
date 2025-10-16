//
//  PlayerList.swift
//  NBA Players
//
//  Created by Luan Damato on 28/07/25.
//

import SwiftUI

struct PlayerList: View {
    var body: some View {
        NavigationView {
            List(players) {
                currentPlayer in
                NavigationLink(destination: PlayerDetail(player: currentPlayer)) {
                    PlayerRow(player: currentPlayer).frame(height: 60)
                }
            }.navigationBarTitle(Text("Jogadores NBA"))
        }
    }
}

#Preview {
    PlayerList()
}
