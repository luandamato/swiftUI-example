//
//  NewFormView.swift
//  Movie Tracker
//
//  Created by Luan Damato on 31/07/25.
//

import SwiftUI

struct NewFormView: View {
    enum NextScreen: Hashable {
        case summary
        case maiorDeIdade
    }
    @State private var nextScreen: NextScreen? = nil

    @State private var name: String = ""
    @State private var birthDate: Date = Date()
    @State private var email: String = ""
    @State private var phone: String = ""
    @State private var dependents: [Dependent] = []
    @State private var user = User(owner: true)

    // Validation states
    @State private var nameValidation: FieldValidation = .none
    @State private var birthDateValidation: FieldValidation = .none
    @State private var emailValidation: FieldValidation = .none
    @State private var phoneValidation: FieldValidation = .none

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Dados Pessoais")) {
                    InputField(
                        title: "Nome",
                        text: $name,
                        validation: nameValidation
                    )
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Nascimento")
                            .font(.caption)
                        DatePicker("", selection: $birthDate, displayedComponents: .date)
                            .labelsHidden()
                    }
                    InputField(
                        title: "Email",
                        text: $email,
                        keyboardType: .emailAddress,
                        validation: emailValidation
                    )
                    InputField( 
                        title: "Telefone",
                        text: Binding(
                            get: { self.phone },
                            set: { self.phone = formatPhone($0) }
                        ),
                        keyboardType: .numberPad,
                        validation: phoneValidation
                    )
                }

                if user.owner {
                    Section(header: HStack {
                        Text("Dependentes")
                        Spacer()
                        NavigationLink(
                            destination: AddDependentScreen { newDep in
                                if let newDep = newDep, dependents.count < 4 {
                                    dependents.append(newDep)
                                }
                            },
                            label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                            }
                        )
                        .disabled(dependents.count >= 4)
                    }) {
                        if dependents.isEmpty {
                            Text("Nenhum dependente adicionado.")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(dependents.indices, id: \.self) { index in
                                HStack {
                                    Text(dependents[index].name)
                                    Spacer()
                                    Button(action: {
                                        dependents.remove(at: index)
                                    }) {
                                        Image(systemName: "trash")
                                            .foregroundColor(.red)
                                    }
                                    .padding(.top, 8)
                                }
                            }
                        }
                    }
                }

                Button("Salvar") {
                    if validateForm() {
                        if isMaiorDeIdade(birthDate) {
                            nextScreen = .maiorDeIdade
                        } else {
                            nextScreen = .summary
                        }
                    }
                }
            }
            .navigationTitle("Formulário")
            .navigationDestination(item: $nextScreen) { screen in
                switch screen {
                case .summary:
                    SummaryView(
                        name: name,
                        birthDate: birthDate,
                        email: email,
                        phone: phone,
                        dependents: dependents
                    )
                case .maiorDeIdade:
                    MaiorDeIdadeView()
                }
            }
        }
    }

    // MARK: - Validation
    func isMaiorDeIdade(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let age = calendar.dateComponents([.year], from: date, to: Date()).year ?? 0
        return age >= 18
    }

    func validateForm() -> Bool {
        var isValid = true
        nameValidation = name.trimmingCharacters(in: .whitespaces).isEmpty ? .invalid : .valid
        if nameValidation == .invalid { isValid = false }

        birthDateValidation = Calendar.current.isDateInToday(birthDate) || birthDate > Date() ? .invalid : .valid
        if birthDateValidation == .invalid { isValid = false }

        emailValidation = isValidEmail(email) ? .valid : .invalid
        if emailValidation == .invalid { isValid = false }

        phoneValidation = phone.count == 15 ? .valid : .invalid // (99) 99999-9999
        if phoneValidation == .invalid { isValid = false }

        return isValid
    }

    func isValidEmail(_ email: String) -> Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }

    func formatPhone(_ value: String) -> String {
        let numbers = value.filter { "0123456789".contains($0) }
        var result = ""
        let mask = "(##) #####-####"
        var index = numbers.startIndex
        for ch in mask where index < numbers.endIndex {
            if ch == "#" {
                result.append(numbers[index])
                index = numbers.index(after: index)
            } else {
                result.append(ch)
            }
        }
        return result
    }
}

// Nova tela para adicionar dependente
struct AddDependentScreen: View {
    @Environment(\.dismiss) var dismiss
    @State private var name: String = ""
    @State private var birthDate: Date = Date()
    var onSave: (Dependent?) -> Void

    var body: some View {
        Form {
            InputField(title: "Nome do dependente", text: $name)
            VStack(alignment: .leading, spacing: 4) {
                Text("Nascimento")
                    .font(.caption)
                DatePicker("", selection: $birthDate, displayedComponents: .date)
                    .labelsHidden()
            }
        }
        .navigationTitle("Novo Dependente")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancelar") {
                    onSave(nil)
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Salvar") {
                    if !name.trimmingCharacters(in: .whitespaces).isEmpty {
                        onSave(Dependent(name: name, birthDate: birthDate))
                    } else {
                        onSave(nil)
                    }
                    dismiss()
                }
            }
        }
    }
}

#Preview {
    NewFormView()
}
