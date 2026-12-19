import Foundation
import Testing

struct LocalizationTests {
    private let app = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "App")

    @Test func everyTextInTheCodeHasAGermanTranslation() throws {
        var used: Set<String> = []
        for file in try FileManager.default.contentsOfDirectory(at: app.appending(path: "Sources"), includingPropertiesForKeys: nil) {
            let source = try String(contentsOf: file, encoding: .utf8)
            used.formUnion(source.matches(of: /String\(localized: "([^"]+)"\)/).map { String($0.1) })
        }
        #expect(!used.isEmpty)

        let data = try Data(contentsOf: app.appending(path: "Localizable.xcstrings"))
        let catalog = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let strings = try #require(catalog["strings"] as? [String: [String: Any]])
        let german = strings.filter { ($0.value["localizations"] as? [String: Any])?["de"] != nil }
        #expect(Set(german.keys) == used)
    }
}
