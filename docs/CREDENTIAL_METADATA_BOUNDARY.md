# Credential metadata boundary correction

December 4, 2026. Independent source audit found the editor rejected credential-like custom fields while backup import and primary decoding could bypass that policy.

The same forbidden-name and known-cookie-marker policy now belongs to AccountField. Direct construction and Codable decoding both use it; the editor calls that shared initializer. Backup import rejects the complete invalid payload before its atomic merge. Organizer decoding and export reconstruction also use validated fields. No credential extraction,authentication or client change was added.

Existing primary data with a rejected field is treated as unreadable. The existing protected recovery flow retains the original Keychain bytes and requires explicit recovery from valid metadata; it does not silently erase or filter records. Synthetic tests check rejected import leaves organizer and primary unchanged,then valid recovery preserves original bytes in the protected Keychain archive.

This policy is a guard against known credential labels and cookie markers,not a universal detector of secrets in arbitrary free text. Notes,aliases and metadata remain unsuitable for passwords or authentication data. Metadata backups are still readable plaintext after explicit warning; password-protected portable backups are not supplied by this correction.

Corrected-source test and review results are pending. No real credentials are used in tests.
