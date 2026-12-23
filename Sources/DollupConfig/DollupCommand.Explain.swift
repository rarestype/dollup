import ArgumentParser
import System_ArgumentParser
import SystemIO

extension DollupCommand where Configuration: DollupConfiguration {
    struct Explain {
        @Argument(
            help: "Paths to Swift files or directories to explain"
        ) var paths: [FilePath]
    }
}
extension DollupCommand.Explain: ParsableCommand {
    static var configuration: CommandConfiguration {
        .init(commandName: "explain")
    }

    func run() throws {
        var failed: Bool = false
        for path: FilePath in self.paths {
            do {
                try Configuration.explain(in: path)
            } catch {
                print("error explaining file '\(path)': \(error)")
                failed = true
            }
        }
        if  failed {
            throw ExitCode.failure
        }
    }
}
