import Darwin
import SwiftUI
import UniformTypeIdentifiers
import REACore

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              data.count < Organizer.maximumBackupSize else { throw BackupError.invalid }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }

    static func read(_ url: URL) throws -> Data {
        guard url.isFileURL else { throw BackupError.invalid }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }

        let descriptor = url.path.withCString {
            Darwin.open($0, O_RDONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW)
        }
        guard descriptor >= 0 else { throw BackupError.invalid }
        defer { _ = Darwin.close(descriptor) }

        var information = stat()
        let maximumSize = Organizer.maximumBackupSize
        guard fstat(descriptor, &information) == 0,
              (information.st_mode & mode_t(S_IFMT)) == mode_t(S_IFREG),
              information.st_size >= 0, information.st_size < off_t(maximumSize) else {
            throw BackupError.invalid
        }

        let file = FileHandle(fileDescriptor: descriptor, closeOnDealloc: false)
        var data = Data()
        while data.count < maximumSize {
            let amount = min(65_536, maximumSize - data.count)
            guard let chunk = try file.read(upToCount: amount), !chunk.isEmpty else { return data }
            data.append(chunk)
        }
        throw BackupError.invalid
    }
}
