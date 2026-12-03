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
    var preferredJobID: String
    var publicUserID: String
    var fields: [Field]
    let createdAt: Date?
    let modifiedAt: Date?
    let lastHandoff: Date?
    let recentPlaceIDs: [String]

    init(account: Account? = nil) {
        description = account?.description ?? ""
        preferredPlaceID = account?.preferredPlaceID ?? ""
        preferredJobID = account?.preferredJobID ?? ""
        publicUserID = account?.publicUserID ?? ""
        fields = (account?.customFields ?? []).map { Field(name: $0.name, value: $0.value) }
        createdAt = account?.createdAt
        modifiedAt = account?.modifiedAt
        lastHandoff = account?.lastUsed
        recentPlaceIDs = account?.recentPlaceIDs ?? []
    }

    func validatedFields() throws -> [AccountField] {
        let credentialNames: Set<String> = [
            "password", "passwd", "passphrase", "cookie", "cookies", "roblosecurity",
            "token", "accesstoken", "refreshtoken", "authtoken", "authorization",
            "authenticationticket", "loginticket", "apikey", "secret", "clientsecret",
            "otp", "totp", "recoverycode", "backupcode"
        ]
        return try fields.map { field in
            let key = field.name.lowercased().filter { $0.isLetter || $0.isNumber }
            guard !credentialNames.contains(key),
                  !field.value.localizedCaseInsensitiveContains(".ROBLOSECURITY"),
                  !field.value.localizedCaseInsensitiveContains("_|WARNING:" + "-DO-NOT-SHARE-THIS")
            else { throw FieldError.credentials }
            return try AccountField(name: field.name, value: field.value)
        }
    }

    enum FieldError: LocalizedError {
        case credentials
        var errorDescription: String? {
            "Custom fields are for non-sensitive labels. Keep sign-in details in Roblox or your password manager."
        }
    }
}

struct ProfileMetadataFields: View {
    @Binding var draft: ProfileMetadataDraft
    var maskIdentity = false

    var body: some View {
        DisclosureGroup("Profile details") {
            ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                TextField("Description (optional)", text: $draft.description)
                    .accessibilityIdentifier("profile-description")
                TextField("Preferred place ID or experience URL", text: $draft.preferredPlaceID)
                    .accessibilityIdentifier("profile-preferred-place")
                Group {
                    if maskIdentity {
                        SecureField("Public Job ID reference (optional)", text: $draft.preferredJobID)
                    } else {
                        TextField("Public Job ID reference (optional)", text: $draft.preferredJobID)
                    }
                }
                .accessibilityIdentifier("profile-preferred-job")
                Text("Save a public server reference with its preferred Place ID. This does not join that server or identify a signed-in account.")
                    .font(.caption).foregroundStyle(.secondary)
                ForEach($draft.fields) { $field in
                    HStack {
                        TextField("Field name", text: $field.name)
                            .accessibilityLabel("Custom field name")
                            .accessibilityIdentifier("custom-field-name-\(field.id)")
                        TextField("Value", text: $field.value)
                            .accessibilityLabel("Custom field value")
                            .accessibilityIdentifier("custom-field-value-\(field.id)")
                        Button(role: .destructive) {
                            draft.fields.removeAll { $0.id == field.id }
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                        .accessibilityLabel("Remove custom field")
                        .accessibilityIdentifier("remove-custom-field-\(field.id)")
                    }
                }
                Text("Use non-sensitive labels only. Never enter passwords, cookies or sign-in codes.")
                    .font(.caption).foregroundStyle(.secondary)
                Button("Add Custom Field") { draft.fields.append(.init()) }
                    .accessibilityIdentifier("add-custom-field")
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

                Group {
                    if maskIdentity {
                        SecureField("Public Roblox user ID or profile URL (optional)", text: $draft.publicUserID)
                    } else {
                        TextField("Public Roblox user ID or profile URL (optional)", text: $draft.publicUserID)
                    }
                }
                .accessibilityIdentifier("profile-public-user-id")
                Text("User-entered public profile metadata does not verify account ownership or a signed-in session.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .padding(.top, 6)
            }
            .frame(maxHeight: 220)
        }
    }
}
