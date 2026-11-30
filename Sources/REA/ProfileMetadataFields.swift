import REACore
import SwiftUI

struct ProfileMetadataDraft {
    struct Field: Identifiable {
        let id = UUID()
        var name = ""
        var value = ""
    }

    var description: String
    var preferredPlaceID: String
    var fields: [Field]

    init(account: Account? = nil) {
        description = account?.description ?? ""
        preferredPlaceID = account?.preferredPlaceID ?? ""
        fields = (account?.customFields ?? []).map { Field(name: $0.name, value: $0.value) }
    }

    func validatedFields() throws -> [AccountField] {
        try fields.map { try AccountField(name: $0.name, value: $0.value) }
    }
}

struct ProfileMetadataFields: View {
    @Binding var draft: ProfileMetadataDraft

    var body: some View {
        DisclosureGroup("Profile details") {
            VStack(alignment: .leading, spacing: 8) {
                TextField("Description (optional)", text: $draft.description)
                    .accessibilityIdentifier("profile-description")
                TextField("Preferred place ID or experience URL", text: $draft.preferredPlaceID)
                    .accessibilityIdentifier("profile-preferred-place")
                ForEach($draft.fields) { $field in
                    HStack {
                        TextField("Field name", text: $field.name)
                        TextField("Value", text: $field.value)
                        Button(role: .destructive) {
                            draft.fields.removeAll { $0.id == field.id }
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                        .accessibilityLabel("Remove custom field")
                    }
                }
                Button("Add Custom Field") { draft.fields.append(.init()) }
                    .disabled(draft.fields.count >= 10)
                    .help("Keep passwords and other credentials out of profile details.")
            }
            .padding(.top, 6)
        }
    }
}
