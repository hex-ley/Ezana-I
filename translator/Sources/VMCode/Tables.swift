final class NamespaceTable {
    var table: [String: Namespace] = [:]
    
    func getNamespace(for identifier: String) -> Namespace {
        if let namespace = table[identifier] {
            return namespace
        } else {
            let namespace = Namespace(identifier: identifier)
            table[identifier] = namespace
            return namespace
        }
    }
}

final class FunctionTable {
    var table: [String: Function] = [:]
    
    func insert(_ function: Function) {
        let fullyQualifiedName = "\(function.namespace.identifier).\(function.identifier)"
        guard table[fullyQualifiedName] == nil else {
            debugPrint("Illegal redeclaration of function: \(fullyQualifiedName)")
            return
        }
        table[fullyQualifiedName] = function
    }
    
    func retrieve(namespace: String, identifier: String) -> Function? {
        let fullyQualifiedName = "\(namespace).\(identifier)"
        return table[fullyQualifiedName]
    }
}

final class AddressTable {
    private var table: [String: Int] = [:]
    private var count: Int = 0
    
    func getUniqueLabel(for label: String) -> String {
        if table[label] == nil {
            table[label] = count
            count += 1
        }
        
        return String(format: "USRADDR_%04d", table[label]!)
    }
}
