//
//  ContentView.swift
//  NBA Players
//
//  Created by Luan Damato on 24/07/25.
//

import SwiftUI

struct ImageView: View {
    var player: Player
    var body: some View {
        VStack {
            Image(player.team.imageName).resizable().aspectRatio(contentMode: .fit)
            Image(player.imageName).padding(.top)
                .clipShape(Circle()).background(
                Circle().foregroundColor(.orange)).overlay(
                    Circle().stroke(Color.white, lineWidth: 4))
                .offset(x: 0, y: -90).padding(.bottom, -90)
                .shadow(radius: 10)
            
        }
    }
}

struct InfosView: View {
    var player: Player
    var body: some View {
        VStack {
            Text(player.name)
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.leading)
            StatText(stat: "Idade", name: "\(player.age) anos").padding(.leading, 20)
            StatText(stat: "Altura", name: player.height).padding(.leading, 20)
            StatText(stat: "Peso", name: "\(player.weight) KG").padding(.leading, 20)
        }
    }
}

struct PlayerDetail: View {
    var player: Player
    var body: some View {
        VStack {
            ImageView(player: player)
            InfosView(player: player)
            Spacer()
        }.edgesIgnoringSafeArea(.top)
    }
}

#Preview {
    PlayerDetail(player: players[1])
}
