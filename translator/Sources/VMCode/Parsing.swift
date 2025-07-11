func parse(multiLine rawInput: String) -> [VMCommand] {
    let output = rawInput
        .components(separatedBy: .newlines)
        .map        { removeComments(from: $0) }
        .filter     { !$0.isEmpty }
        .compactMap { parse(singleLine: $0) }
    
    return output
}

func parse(singleLine rawInput: String) -> VMCommand? {
    let input = removeComments(from: rawInput)

    if let tokens = matchBasicCommand(input) {
        return parseBasicCommand(tokens)
    }
    if let tokens = matchLabelCommand(input) {
        return parseLabelCommand(tokens)
    }
    if let tokens = matchIndexCommand(input) {
        return parseIndexCommand(tokens)
    }
    
    debugPrint("input does not match any command format: \(rawInput)")
    return nil
}





fileprivate func matchBasicCommand(_ input: String) -> Substring? {
    let basicCommand = #/
        (?<command> [a-z]+ )
    /#

    guard let match = input.wholeMatch(of: basicCommand) else {
        return nil
    }
    return match.command
}

fileprivate func matchLabelCommand(_ input: String) -> (command: Substring, label: Substring)? {
    let labelCommand = #/
        (?<command> [a-z\-]+ ) \s+
        (?<label>   \w+      )
    /#

    guard let match = input.wholeMatch(of: labelCommand) else {
        return nil
    }
    return (match.command, match.label)
}

fileprivate func matchIndexCommand(_ input: String) -> (command: Substring, arg1: Substring, arg2: Int)? {
    let indexCommand: Regex = #/
        (?<command> [a-z]+  ) \s+        
        (?<arg1>    [\w\.]+ ) \s+
        (?<arg2>    \d+     )
    /#

    guard let match = input.wholeMatch(of: indexCommand),
          let arg2 = Int(match.arg2)
    else {
        return nil
    }
    return (match.command, match.arg1, arg2)
}





func parseBasicCommand(_ input: Substring) -> VMCommand? {
    switch input {
    case "add":     return .Add
    case "sub":     return .Sub
    case "and":     return .And
    case "or":      return .Or
    case "neg":     return .Neg
    case "not":     return .Not
    case "eq":      return .Eq
    case "gt":      return .Gt
    case "lt":      return .Lt
    case "return":  return .Return
    default:        return nil
    }
}

func parseLabelCommand(_ input: (command: Substring, label: Substring)) -> VMCommand? {
    let command = input.command
    let label   = String(input.label)

    switch command {
    case "label":   return .Label(label: label)
    case "goto":    return .Goto(label: label)
    case "if-goto": return .IfGoto(label: label)
    default:        return nil
    }
}

func parseIndexCommand(_ input: (command: Substring, arg1: Substring, arg2: Int)) -> VMCommand? {
    let command = input.command
    let arg1    = input.arg1
    let arg2    = input.arg2
    
    if (command, arg1) == ("push", "constant") {
        guard arg2 <= UInt16.max else {
            debugPrint("constant is out of range: \(UInt16.max) < \(arg2)")
            return nil
        }
        return .PushConstant(const: UInt16(arg2))
    }

    guard arg2 <= UInt8.max else {
        debugPrint("index is out of range: \(UInt8.max) < \(arg2)")
        return nil
    }
    let index = UInt8(arg2)
    
    switch (command, arg1) {
    case ("push", "argument"): return .PushArgument(index: index)
    case ("push", "local"   ): return .PushLocal   (index: index)
    case ("push", "this"    ): return .PushThis    (index: index)
    case ("push", "that"    ): return .PushThat    (index: index)
    case ("push", "pointer" ): return .PushPointer (index: index)
    case ("push", "static"  ): return .PushStatic  (index: index)
    case ("push", "temp"    ): return .PushTemp    (index: index)
    case ("pop",  "argument"): return .PopArgument (index: index)
    case ("pop",  "local"   ): return .PopLocal    (index: index)
    case ("pop",  "this"    ): return .PopThis     (index: index)
    case ("pop",  "that"    ): return .PopThat     (index: index)
    case ("pop",  "pointer" ): return .PopPointer  (index: index)
    case ("pop",  "static"  ): return .PopStatic   (index: index)
    case ("pop",  "temp"    ): return .PopTemp     (index: index)
    
    case ("function", _):
        guard let (ns, id) = matchNamespaceAndIdentifier(String(arg1)) else { break }
        return .Function(namespace: ns, identifier: id, nLcls: index)
    
    case ("call", _):
        guard let (ns, id) = matchNamespaceAndIdentifier(String(arg1)) else { break }
        return .Call(namespace: ns, identifier: id, nArgs: index)

    default: break
    }
    
    return nil
}
