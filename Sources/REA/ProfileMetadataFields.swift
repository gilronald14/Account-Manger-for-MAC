import Foundation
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
    let createdAt: Date?
    let modifiedAt: Date?
    let lastHandoff: Date?
    let recentPlaceIDs: [String]

    init(account: Account? = nil) {
        description = account?.description ?? ""
        preferredPlaceID = account?.preferredPlaceID ?? ""
        fields = (account?.customFields ?? []).map { Field(name: $0.name, value: $0.value) }
        createdAt = account?.createdAt
        modifiedAt = account?.modifiedAt
        lastHandoff = account?.lastUsed
        recentPlaceIDs = account?.recentPlaceIDs ?? []
    }

    func validatedFields() throws -> [AccountField] {
        try fields.map { try AccountField(name: $0.name, value: $0.value) }
    }
}

struct ProfileMetadataFields: View {
    @Binding var draft: ProfileMetadataDraft

    var body: some View {
        DisclosureGroup("Profile details") {
            ScrollView {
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
                LabeledContent("Local profile created", value: draft.createdAt.map {
                    $0.formatted(date: .abbreviated, time: .shortened)
                } ?? "Unknown")
                LabeledContent("Details last saved", value: draft.modifiedAt.map {
                    $0.formatted(date: .abbreviated, time: .shortened)
                } ?? "Unknown")
                if let date = draft.lastHandoff {
                    LabeledContent("Last browser handoff") {
                        Text(date.formatted(date: .abbreviated, time: .shortened))
                    }
                }
                if !draft.recentPlaceIDs.isEmpty {
                    LabeledContent("Recent place IDs") {
                        Text(draft.recentPlaceIDs.joined(separator: ", "))
                            .textSelection(.enabled)
                    }
                }
            }
            .padding(.top, 6)
            }
            .frame(maxHeight: 220)
        }
    }
}
