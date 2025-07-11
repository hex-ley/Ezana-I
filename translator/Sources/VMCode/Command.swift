public enum VMCommand: Equatable {
    case Add
    case Sub
    case Neg
    case Eq
    case Lt
    case Gt
    case And
    case Or
    case Not
    
    case PushConstant   (const: UInt16)
    case PushLocal      (index: UInt8)
    case PushArgument   (index: UInt8)
    case PushThis       (index: UInt8)
    case PushThat       (index: UInt8)
    case PushPointer    (index: UInt8)
    case PushStatic     (index: UInt8)
    case PushTemp       (index: UInt8)
    
    case PopLocal       (index: UInt8)
    case PopArgument    (index: UInt8)
    case PopThis        (index: UInt8)
    case PopThat        (index: UInt8)
    case PopPointer     (index: UInt8)
    case PopStatic      (index: UInt8)
    case PopTemp        (index: UInt8)
    
    case Label          (label: String)
    case Goto           (label: String)
    case IfGoto         (label: String)
    
    case Function       (namespace: String, identifier: String, nLcls: UInt8)
    case Call           (namespace: String, identifier: String, nArgs: UInt8)
    case Return
}
