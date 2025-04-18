macro package easyapi.macros

public macro RouterGroup(attrs: Tokens, input: Tokens): Tokens {
    let mainPath = if (attrs.size == 1 && attrs.get(0).kind == STRING_LITERAL) {
        attrs.get(0).value
    } else {
        ""
    }

    if (mainPath.isEmpty()) {
        return input
    }

    var output = Tokens()
    let c = parseProgram(input)
    for (d in c.decls) {
        if (let Some(d) <- (d as VarDecl)) {
            d.dump()
            println(d.expr.toTokens())
            var expr = Tokens()
            for (t in d.expr.toTokens()) {
                expr += if (t.kind == STRING_LITERAL) {
                    Token(STRING_LITERAL, mainPath + t.value)
                } else {
                    t
                }
            }
            d.expr = CallExpr(expr)
        }
        output += d.toTokens()
    }

    output
}
