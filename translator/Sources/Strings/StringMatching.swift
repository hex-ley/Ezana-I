func matchNamespaceAndIdentifier(_ input: String) -> (namespace: String, identifier: String)? {
    let fullyQualifiedName = #/
        (?<namespace>  \w+ ) \.
        (?<identifier> \w+ )
    /#
    
    guard let match = input.wholeMatch(of: fullyQualifiedName) else {
        debugPrint("could not match input: \(input)")
        return nil
    }
    
    let namespace  = String(match.1)
    let identifier = String(match.2)
    return (namespace, identifier)
}
