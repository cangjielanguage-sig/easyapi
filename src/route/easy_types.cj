package easyapi.route

public type EasyHandler = (EasyContext) -> Unit

public type ResponseHook = (EasyContext) -> Unit

enum NodeType <: ToString {
    | Static
    | Root
    | Param
    | CatchAll

    public operator func ==(that: NodeType): Bool {
        match ((this, that)) {
            case (Static, Static) => true
            case (Root, Root) => true
            case (Param, Param) => true
            case (CatchAll, CatchAll) => true
            case _ => false
        }
    }

    public operator func !=(that: NodeType): Bool {
        return !(this == that)
    }

    public func toString(): String {
        match (this) {
            case Static => "Static"
            case Root => "Root"
            case Param => "Param"
            case CatchAll => "CatchAll"
        }
    }
}

enum EasyRequestMethod <: ToString {
    | GET
    | POST
    | PUT
    | DELETE
    | HEAD
    | OPTIONS
    | PATCH

    public func toString(): String {
        match (this) {
            case GET => "GET"
            case POST => "POST"
            case PUT => "PUT"
            case DELETE => "DELETE"
            case HEAD => "HEAD"
            case OPTIONS => "OPTIONS"
            case PATCH => "PATCH"
        }
    }
}
