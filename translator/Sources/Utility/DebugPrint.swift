#if os(macOS)
import Darwin.POSIX.unistd
#elseif os(Linux)
import Glibc
#endif

enum TerminalTextStyle: String {
    case redBold    = "\u{001b}[1;31m"
    case greenBold  = "\u{001b}[1;32m"
    case yellowBold = "\u{001b}[1;33m"
    case cyanBold   = "\u{001b}[1;36m"
    case none       = ""
}

public func isTTY() -> Bool {
    return isatty(STDOUT_FILENO) != 0
}

func debugPrint(_ message: @autoclosure () -> String,
                  styling: @autoclosure () -> TerminalTextStyle = .none,
                _ filepath: String = #file,
                _ function: String = #function,
                _ linenum:  UInt   = #line
) {
    #if DEBUG
    let isTTY = isTTY()
    let debug = isTTY ? "\u{001b}[33m"   : ""
    let reset = isTTY ? "\u{001b}[0m"    : ""
    let style = isTTY ? styling().rawValue : ""
    
    let filename = filepath.firstMatch(of: #/[^/]+$/#)?.output ?? "_file_?_"
    let debugmsg = "\(debug)[DEBUG]:\(reset) [\(filename):\(linenum)] \(style)\(function) - \(message())\(reset)"
    print(debugmsg)
    fflush(stdout)
    #endif
}
