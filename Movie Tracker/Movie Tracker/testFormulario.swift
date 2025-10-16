//
//  testFormulario.swift
//  Movie Tracker
//
//  Created by Luan Damato on 31/07/25.
//

import SwiftUI

struct User {
    var owner: Bool
}

struct Dependent: Identifiable {
    let id = UUID()
    var name: String = ""
    var birthDate: Date = Date()
}

enum FieldValidation {
    case none, valid, invalid
}

struct InputField: View {
    let title: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var validation: FieldValidation = .none
    var onEditingChanged: ((Bool) -> Void)? = nil

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
            TextField(title, text: $text, onEditingChanged: { editing in
                isFocused = editing
                onEditingChanged?(editing)
            })
            .keyboardType(keyboardType)
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(borderColor, lineWidth: 1)
            )
            .focused($isFocused)
        }
    }

    private var borderColor: Color {
        if isFocused { return .black }
        switch validation {
        case .valid: return .green
        case .invalid: return .red
        default: return .gray.opacity(0.5)
        }
    }
}

struct FormView: View {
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
    @State private var shouldNavigate = false

    // Validation states
    @State private var nameValidation: FieldValidation = .none
    @State private var birthDateValidation: FieldValidation = .none
    @State private var emailValidation: FieldValidation = .none
    @State private var phoneValidation: FieldValidation = .none
    @State private var dependentsValidation: [FieldValidation] = []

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
                        Button(action: {
                            dependents.append(Dependent())
                            dependentsValidation.append(.none)
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .disabled(dependents.count >= 4)
                    }) {
                        if (dependents.isEmpty){
                            Text("Nenhum Dependente cadastrado ")
                        }
                        ForEach(dependents.indices, id: \.self) { index in
                            VStack(alignment: .leading) {
                                HStack(alignment: .center) {
                                    InputField(
                                        title: "Nome do dependente",
                                        text: $dependents[index].name,
                                        validation: dependentsValidation.indices.contains(index*2) ? dependentsValidation[index*2] : .none
                                    )
                                    Spacer()
                                    Button(action: {
                                        dependents.remove(at: index)
                                        dependentsValidation.removeSubrange(index*2...(index*2+1))
                                    }) {
                                        Image(systemName: "trash")
                                            .foregroundColor(.red)
                                    }
                                    .padding(.top, 8)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Nascimento")
                                        .font(.caption)
                                    DatePicker("", selection: $dependents[index].birthDate, displayedComponents: .date)
                                        .labelsHidden()
                                        .padding(10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(dependentsValidation.indices.contains(index*2+1) ?
                                                        (dependentsValidation[index*2+1] == .valid ? .green : (dependentsValidation[index*2+1] == .invalid ? .red : .gray.opacity(0.5)))
                                                        : .gray.opacity(0.5), lineWidth: 1)
                                        )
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

            dependentsValidation = []
            for dep in dependents {
                let nameValid = dep.name.trimmingCharacters(in: .whitespaces).isEmpty ? FieldValidation.invalid : .valid
                let birthValid = dep.birthDate > Date() ? FieldValidation.invalid : .valid
                dependentsValidation.append(nameValid)
                dependentsValidation.append(birthValid)
                if nameValid == .invalid || birthValid == .invalid { isValid = false }
            }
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

struct FormView_Previews: PreviewProvider {
    static var previews: some View {
        FormView()
    }
}
