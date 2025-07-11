import Testing
import Foundation
@testable import ezana

@Suite("VM Command Parsing")
struct Parsing {

    @Test("Valid Commands", arguments: [
        ("add",                  VMCommand.Add                      ),
        ("  sub  ",              VMCommand.Sub                      ),
        ("neg // comment",       VMCommand.Neg                      ),
        ("   return ",           VMCommand.Return                   ),
        ("  or// :D  ",          VMCommand.Or                       ),
        
        (" goto  LABEL_01 ",     VMCommand.Goto(label: "LABEL_01")  ),
        ("if-goto LABEL_02",     VMCommand.IfGoto(label: "LABEL_02")),
        ("label label",          VMCommand.Label(label: "label")    ),
        ("goto LABEL_01 // :-)", VMCommand.Goto(label: "LABEL_01")  ),
        ("if-goto goto",         VMCommand.IfGoto(label: "goto")    ),
        ("label   h//h",         VMCommand.Label(label: "h")        ),
        
        ("push  constant  123",  VMCommand.PushConstant(const: 123) ),
        ("push local 0",         VMCommand.PushLocal(index: 0)      ),
        ("  push argument 2 //", VMCommand.PushArgument(index: 2)   ),
        ("push static 10",       VMCommand.PushStatic(index: 10)    ),
        ("push this 3 // :P ",   VMCommand.PushThis(index: 3)       ),
        ("push temp 3 // :P ",   VMCommand.PushTemp(index: 3)       ),
        
        ("pop local 0",          VMCommand.PopLocal(index: 0)       ),
        ("  pop argument 2 //",  VMCommand.PopArgument(index: 2)    ),
        ("pop static 10",        VMCommand.PopStatic(index: 10)     ),
        ("pop that 3 // :P ",    VMCommand.PopThat(index: 3)        ),
        ("  pop pointer 5 //",   VMCommand.PopPointer(index: 5)     ),
        
        ("function a.b 5 // :P", VMCommand.Function(namespace: "a", identifier: "b", nLcls: 5)),
        (" function abc.func 3", VMCommand.Function(namespace: "abc", identifier: "func", nLcls: 3)),
        (" call 123.12_4 3 // ", VMCommand.Call(namespace: "123", identifier: "12_4", nArgs: 3)),
        (" call a.b 0 // :D ",   VMCommand.Call(namespace: "a", identifier: "b", nArgs: 0)),
    ])
    func parseValidCommands(_ rawInput: String,
                            _ expected: VMCommand)
    {
        #expect(parse(singleLine: rawInput) == expected)
    }

    
    
    @Test("Invalid Commands", arguments: [
        ("//"),
        (""),
        ("bruh"),
        ("cool func.call 123"),
        ("add LABEL001"),
        ("gt cool.func 2"),
        ("gotoLABEL_01"),
        ("goto cool.func 1"),
        ("ifg-oto LABEL_01"),
        ("label LABEL_01 /oops"),
        ("poplocal 0"),
        ("pull argument 2"),
        ("push constant -3"),
        ("push pointer 1234"),
        ("pop segment 3"),
        ("pop local"),
        ("push"),
        ("function nonamespace 3"),
        ("function 4"),
        ("call h 3"),
    ])
    func parseInvalidCommands(_ rawInput: String)
    {
        #expect(parse(singleLine: rawInput) == nil)
    }

}
