import ArgumentParser
import Foundation

@main
struct Ezana: ParsableCommand {

    static let configuration = CommandConfiguration(
        commandName: "Ezana-I",
        abstract: "Translates Hack VM Code into Isomer-16 Instructions to run on the Cody Computer"
    )
    
    @Argument(
        help: "Path to the Directory containing the VM Files to translate", 
        completion: .directory
    )
    var directoryPath: String
    
    @Argument(
        help: "Path to an Output File to write to", 
        completion: .file()
    )
    var outputFile: String
    

    
    mutating func run() throws {
        
        let fm = FileManager.default
        let currentDirectory = fm.currentDirectoryPath + "/"
        let workingDirectory = (directoryPath.hasPrefix("/") ? currentDirectory : "") + directoryPath + "/"
        let filepathOutput   = (outputFile.hasPrefix("/")    ? currentDirectory : "") + outputFile

        let vmFiles = try fm
            .contentsOfDirectory(atPath: workingDirectory)
            .filter { $0.hasSuffix(".vm") }
        
        var fileContents = String()
        fileContents.reserveCapacity(16384)
        
        for filename in vmFiles {
            debugPrint("found file: \(filename)")
            let filepath = workingDirectory + filename
            let rawVMCode = try String(contentsOfFile: filepath)
            fileContents.append("\n")
            fileContents.append(rawVMCode)
        }
        
        let commands  = ezana.parse(multiLine: fileContents)
        let unchecked = UncheckedVMCode(from: commands)
        let assembly  = generateAssembly(from: unchecked)
        try assembly.write(to: URL(fileURLWithPath: filepathOutput), atomically: true, encoding: .utf8)
    }
}
