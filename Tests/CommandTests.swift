import Foundation
import Testing

struct CommandTests {
    @Test(arguments: [("pep://on", Command.on), ("pep://off", .off), ("pep://toggle", .toggle), ("PEP://Toggle/", .toggle)])
    func reads(text: String, command: Command) throws {
        #expect(Command(try #require(URL(string: text))) == command)
    }

    @Test(arguments: ["pep://", "pep:on", "pep://sleep", "pep://on/off", "https://on"])
    func ignores(text: String) throws {
        #expect(Command(try #require(URL(string: text))) == nil)
    }
}
