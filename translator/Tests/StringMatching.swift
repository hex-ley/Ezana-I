import Testing
import Foundation
@testable import ezana

@Suite("String Matching")
struct StringMatching {
    
    @Test("Valid Fully Qualified Name", arguments: [
        ("some",         "func"     ),
        ("long_name",    "cool_func"),
        ("namespace123", "1234func" ),
        ("123_aaa",      "_123bbb"  ),
        ("1",            "a"        ),
    ])
    func matchValidFullyQualifiedName(_ namespace:  String,
                                      _ identifier: String)
    {
        let input = "\(namespace).\(identifier)"
        let output = matchNamespaceAndIdentifier(input)
        
        #expect(output != nil)
        #expect(output! == (namespace, identifier))
    }
    
    
    
    @Test("Invalid Fully Qualified Name", arguments: [
        "",
        "coolFunction",
        "another_coolFunc",
        "_123123_",
    ])
    func matchInvalidFullyQualifiedName(_ input:  String)
    {
        let output = matchNamespaceAndIdentifier(input)
        
        #expect(output == nil)
    }
}
