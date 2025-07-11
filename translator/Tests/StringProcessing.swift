import Testing
import Foundation
@testable import ezana

@Suite("String Processing")
struct StringProcessing {
    
    @Test("Basic String without Comment", arguments: [
        ("   some basic test  string  ", "some basic test  string"  ),
        ("awdawd blablaba 123",          "awdawd blablaba 123"      ),
        (" awdawd // // commend  ",      "awdawd"                   ),
        (" bbb/ bbb ",                   "bbb/ bbb"                 ),
    ])
    func removingComments(_ rawInput: String,
                          _ expected: String)
    {
        #expect(expected == removeComments(from: rawInput))
    }
}
