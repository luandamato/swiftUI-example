//
//  Summary.swift
//  Movie Tracker
//
//  Created by Luan Damato on 31/07/25.
//

import SwiftUI

struct SummaryView: View {
    let name: String
    let birthDate: Date
    let email: String
    let phone: String
    let dependents: [Dependent]

    var body: some View {
        List {
            Section(header: Text("Usuário")) {
                Text("Nome: \(name)")
                Text("Nascimento: \(birthDate.formatted(date: .abbreviated, time: .omitted))")
                Text("Email: \(email)")
                Text("Telefone: \(phone)")
            }
            if !dependents.isEmpty {
                Section(header: Text("Dependentes")) {
                    ForEach(dependents) { dep in
                        VStack(alignment: .leading) {
                            Text("Nome: \(dep.name)")
                            Text("Nascimento: \(dep.birthDate.formatted(date: .abbreviated, time: .omitted))")
                        }
                    }
                }
            }
        }
        .navigationTitle("Resumo")
    }
}

struct MaiorDeIdadeView: View {
    var body: some View {
        Text("Você é maior de 18 anos!")
            .font(.title)
            .padding()
    }
}

#Preview {
    SummaryView(name: "teste", birthDate: Date(), email: "teste@teste.com", phone: "(99)99999-9999", dependents: [Dependent(name: "teste 1", birthDate: Date())])
}
