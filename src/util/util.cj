package easyapi.util

public func resolveRouterPath(str: String): String {
    var s = str
    while (s.contains("//")) {
        s = s.replace("//", "/")
    }
    s
}

public func isRequestMethod(m: String): Bool {
    match (m) {
        case "get" | "post" | "put" | "delete" | "head" | "options" | "patch" => true
        case _ => false
    }
}
