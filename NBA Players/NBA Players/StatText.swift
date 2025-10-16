//
//  StatText.swift
//  NBA Players
//
//  Created by Luan Damato on 28/07/25.
//

import SwiftUI

struct StatText: View {
    var stat = "nome"
    var name = "Teste"
    var body: some View {
        HStack {
            Text("\(stat):").fontWeight(.semibold).font(.system(size: 20))
            Text(name)
            Spacer()
        }
    }
}

#Preview {
    StatText()
}
