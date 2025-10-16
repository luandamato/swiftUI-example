//
//  PlayerRow.swift
//  NBA Players
//
//  Created by Luan Damato on 28/07/25.
//

import SwiftUI

struct PlayerRow: View {
    var player: Player
    var body: some View {
        HStack {
            Image(player.imageName).resizable().aspectRatio(contentMode: .fit)
                .clipShape(Circle()).background(
                    Circle().foregroundColor(player.team.color))
            Text(player.name).font(.title2)
            Spacer()
        }
    }
}


#Preview {
    PlayerList()
}
