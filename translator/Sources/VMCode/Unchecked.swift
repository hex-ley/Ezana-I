final class UncheckedVMCode {
    
    let namespaces = NamespaceTable()
    let functions  = FunctionTable()
    let addresses  = AddressTable()
    
    init(from commands: [VMCommand]) {
        var currentNamespace: Namespace?
        var currentFunction:  Function?
        
        for command in commands {
            if case .Function(let namespace, let identifier, _) = command {
                currentNamespace = namespaces.getNamespace(for: namespace)
                currentFunction  = Function(namespace: currentNamespace!, identifier: identifier)
                functions.insert(currentFunction!)
                
                debugPrint("\(currentFunction!.labelEntryPoint) <= \(namespace).\(identifier)")
                continue
            }
            
            guard let currentFunction else {
                debugPrint("no function to append command to: \(command)")
                continue
            }
            
            currentFunction.appendCommand(command, addresses)
        }
    }
    
    
    
    func getLabelFor(namespace: String, identifier: String) -> String? {
        let fullyQualifiedName: String = "\(namespace).\(identifier)"
        debugPrint("trying to find label for: \"\(fullyQualifiedName)\"")
        
        if UncheckedVMCode.jackStandardLibrary.contains(fullyQualifiedName) {
            debugPrint("found matching in stdlib")
            return "stdlib_\(fullyQualifiedName)"
        }
        
        if let function = functions.retrieve(namespace: namespace, identifier: identifier) {
            debugPrint("found matching in vmcode")
            return String(format: "USRFUNC_%04d", function.ID)
        }
        
        debugPrint("could not find matching function")
        return nil
    }
    
    
    
    private static let jackStandardLibrary: Set<String> = [
        "Array.new",
        "Array.dispose",
        
        "Keyboard.keyPressed",
        "Keyboard.readChar",
        "Keyboard.readLine",
        "Keyboard.readInt",
        
        "Math.abs",
        "Math.max",
        "Math.min",
        "Math.multiply",
        "Math.divide",
        "Math.sqrt",
        
        "Memory.alloc",
        "Memory.deAlloc",
        "Memory.peek",
        "Memory.poke",
        
        "Output.moveCursor",
        "Output.printChar",
        "Output.printString",
        "Output.printInt",
        "Output.println",
        "Output.backSpace",
        
        "Screen.clearScreen",
        "Screen.setColor",
        "Screen.drawPixel",
        "Screen.drawLine",
        "Screen.drawRectangle",
        "Screen.drawCircle",
        
        "String.new",
        "String.dispose",
        "String.length",
        "String.charAt",
        "String.setCharAt",
        "String.appendChar",
        "String.eraseLastChar",
        "String.intValue",
        "String.setInt",
        "String.backSpace",
        "String.doubleQuote",
        "String.newLine",
        
        "Sys.error",
        "Sys.halt",
        "Sys.wait",
    ]
}
















final class Function {

    private static var counter: Int = 0
    private static var uniqueID: Int {
        let output = counter
        counter += 1
        return output
    }
    
    let ID: Int
    var commands: [VMCommand] = []
    var localVariables: Int
    
    var labelEntryPoint: String {
        String(format: "USRFUNC_%04d", ID)
    }
    
    init(namespace  ns: Namespace,
         identifier id: String)
    {
        self.ID = Function.uniqueID
        
        self.namespace  = ns
        self.identifier = id
        
        self.accessesStaticVariables = false
        
        self.localVariables = 0
    }
    
    let namespace:  Namespace
    let identifier: String
    
    private(set) var accessesStaticVariables: Bool
    
    var fullyQualifiedName: String {
        "\(self.namespace.identifier).\(self.identifier)"
    }
            
    
    
    
    func appendCommand(_ command: VMCommand, _ symbols: AddressTable) {
        
        var commandToAppend = command
        
        switch command {
        case .PushStatic(index: let index),
             .PopStatic (index: let index):
            namespace.updateNumberOfStaticVariables(foundIndex: index)
            accessesStaticVariables = true
            
        case .PushLocal (index: let index),
             .PopLocal  (index: let index):
            localVariables = max(localVariables, Int(index) + 1)
            
        case .Label  (label: let label): commandToAppend = .Label (label: symbols.getUniqueLabel(for: "label_\(ID)_\(label)"))
        case .Goto   (label: let label): commandToAppend = .Goto  (label: symbols.getUniqueLabel(for: "label_\(ID)_\(label)"))
        case .IfGoto (label: let label): commandToAppend = .IfGoto(label: symbols.getUniqueLabel(for: "label_\(ID)_\(label)"))
        
        default: break
        }
        
        commands.append(commandToAppend)
    }
    

    

}










final class Namespace {
    
    private static var counter: Int = 0
    private static var uniqueID: Int {
        let output = counter
        counter += 1
        return output
    }
    
    init(identifier: String) {
        self.identifier = identifier
        self.uniqueID   = Namespace.uniqueID
    }
    
    let identifier: String
    let uniqueID: Int
    private(set) var staticVariables: UInt8 = 0
    
    var staticSegment: String {
        String(format: "USRSTAT_%04d", uniqueID)
    }
    
    func updateNumberOfStaticVariables(foundIndex index: UInt8) {
        staticVariables = max(staticVariables, index + 1)
    }
}






