
@resultBuilder
enum MultilineStringBuilder {
    
    static func buildBlock(_ parts: String...) -> String {
        parts.filter( {!$0.isEmpty} ).joined(separator: "\n")
    }
    
    static func buildArray(_ components: [String]) -> String {
        components.filter( {!$0.isEmpty} ).joined(separator: "\n")
    }
    
    static func buildEither(first component: String) -> String {
        return component
    }

    static func buildEither(second component: String) -> String {
        return component
    }
    
    static func buildOptional(_ component: String?) -> String {
        return component ?? ""
    }
    
}

func MultilineString(@MultilineStringBuilder _ content: () -> String) -> String {
    content()
}
