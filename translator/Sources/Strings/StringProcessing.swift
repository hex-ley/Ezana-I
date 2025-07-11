import RegexBuilder

func removeComments(from input: String) -> String {
    let comment = Regex {
        "//"
        ZeroOrMore(.anyNonNewline)
    }

    let output = input
        .replacing(comment, with: "")
        .trimmingCharacters(in: .whitespaces)
        
    return output
}
