@MultilineStringBuilder
func generateAssembly(from code: UncheckedVMCode) -> String {
    ".include \"stdlibrary.asm\""
    " "
    
    for namespace in code.namespaces.table.values {
        if namespace.staticVariables > 0 {
            namespace.staticSegment
            for _ in 1...namespace.staticVariables {
                >>".WORD 0"
            }
        }
    }
    
    " "
    
    for function in code.functions.table.values {
        
        if function.fullyQualifiedName == "Main.main" {
            "USRFUNC_MAIN"
        }
        
        function.labelEntryPoint
        
        if function.accessesStaticVariables {
            >>"#SETST " + function.namespace.staticSegment
        }
        
        if function.localVariables > 0 {
            for _ in 1...function.localVariables {
                >>"#PHBYT 0"
            }
        }
        
        for command in function.commands {
            switch command {
            case .Add:    >>"#WDADD"
            case .Sub:    >>"#WDSUB"
            case .Neg:    >>"#WDNEG"
            case .Eq:     >>"#WDEQU"
            case .Lt:     >>"#WDLET"
            case .Gt:     >>"#WDGRT"
            case .And:    >>"#WDAND"
            case .Or:     >>"#WDOOR"
            case .Not:    >>"#WDNOT"
            case .Return: >>"#FNRET"
            
            case .PushPointer   (index: let index): index == 0 ? >>"#PHPTA" : >>"#PHPTB"
            case .PopPointer    (index: let index): index == 0 ? >>"#PLPTA" : >>"#PLPTB"
            
            case .PushConstant  (const: let c): >>"#PHIMM \(c)"
            case .PushLocal     (index: let i): >>"#PHLCL \(i)"
            case .PushArgument  (index: let i): >>"#PHARG \(i)"
            case .PushThis      (index: let i): >>"#PHTHI \(i)"
            case .PushThat      (index: let i): >>"#PHTHA \(i)"
            case .PushStatic    (index: let i): >>"#PHSTA \(i)"
            case .PushTemp      (index: let i): >>"#PHTMP \(i)"
            case .PopLocal      (index: let i): >>"#PLLCL \(i)"
            case .PopArgument   (index: let i): >>"#PLARG \(i)"
            case .PopThis       (index: let i): >>"#PLTHI \(i)"
            case .PopThat       (index: let i): >>"#PLTHA \(i)"
            case .PopStatic     (index: let i): >>"#PLSTA \(i)"
            case .PopTemp       (index: let i): >>"#PLTMP \(i)"
            
            case .Label         (label: let label): label
            case .Goto          (label: let label): >>"#JGOTO \(label)"
            case .IfGoto        (label: let label): >>"#IGOTO \(label)"
                
            case .Call(namespace: let ns, identifier: let id, nArgs: let nArgs):
                >>"#FNCAL \(nArgs), " + code.getLabelFor(namespace: ns, identifier: id)!
                if function.accessesStaticVariables {
                    >>"#SETST " + function.namespace.staticSegment
                }
            
            case .Function(namespace: _, identifier: _, nLcls: _):
                ""
            }
        }
        " "
    }
}





// MARK: fileprivate helpers
prefix operator >>

/// indents the operand with 16 spaces
fileprivate prefix func >> (string: String) -> String {
    return String(repeating: " ", count: 16) + string
}
