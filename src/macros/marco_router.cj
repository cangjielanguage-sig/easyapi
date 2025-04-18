macro package easyapi.macros

public macro RouterGroup(attrs: Tokens, input: Tokens): Tokens {
    let mainPath = if (attrs.size == 1 && attrs.get(0).kind == STRING_LITERAL) {
        attrs.get(0).value
    } else {
        ""
    }

    if (mainPath.isEmpty()) { // 无有效的路由分组
        return input
    }

    var output = Tokens()
    let c = parseProgram(input)
    for (d in c.decls) {
        if (let Some(d) <- (d as VarDecl)) {
            if (isRouteRequestExpr(d)) {
                var expr = Tokens()
                var appended = false
                d.expr.dump()
                let exprTokens = d.expr.toTokens()
                for (idx in 0..exprTokens.size) {
                    let t = exprTokens[idx]
                    let nT = if (!appended && t.kind == STRING_LITERAL) { // 普通字符串
                        appended = true
                        Token(STRING_LITERAL, resolveRouterPath(mainPath + t.value))
                    } else if (appended && t.kind == STRING_LITERAL && expr[expr.size - 1].kind == ADD) { // 合并字符串
                        let lastT = expr[expr.size - 2]
                        expr = expr[..expr.size - 2]
                        Token(STRING_LITERAL, resolveRouterPath(lastT.value + t.value))
                    } else { // 其他Token
                        t
                    }
                    expr += nT
                }
                d.expr = CallExpr(expr)
            }
        }
        output += d.toTokens()
    }

    output
}

func isRouteRequestExpr(d: VarDecl): Bool {
    if (d.keyword.kind != LET) {
        return false
    }
    if (((d.pattern as WildcardPattern)?.wildcard.kind ?? IDENTIFIER) != WILDCARD) {
        return false
    }
    let expr: CallExpr = if (let Some(expr) <- (d.expr as CallExpr)) {
        expr
    } else {
        return false
    }
    let callFunc: MemberAccess = if (let Some(callFunc) <- (expr.callFunc as MemberAccess)) {
        callFunc
    } else {
        return false
    }
    if ((callFunc.baseExpr as CallExpr)?.toTokens().toString() != "getRouter()") {
        return false
    }
    return isRequestMethod(callFunc.field.value)
}
