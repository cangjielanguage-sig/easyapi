macro package easyapi.macros

public macro EasyApiMain(input: Tokens): Tokens {
    quote(
    public let _mainRouter = EasyRoute()

    public func getRouter(): EasyRoute {
        _mainRouter
    }

    $input
)
}

public macro FilterMapping(input: Tokens): Tokens {
    try {
        parseExpr(input)
        return quote(let _ = getRouter().filter($input))
    } catch (_: Exception) {
        let decl = parseDecl(input)
        let name = ((decl as ClassDecl)?.identifier) ?? Token()
        return quote(
            let _ = getRouter().filter($name())
            $input
        )
    }
}

public macro Info(input: Tokens): Tokens {
    quote(getRouter().logger.info($input))
}

public macro Debug(input: Tokens): Tokens {
    quote(getRouter().logger.debug($input))
}

public macro Warn(input: Tokens): Tokens {
    quote(getRouter().logger.warn($input))
}

public macro Error(input: Tokens): Tokens {
    quote(getRouter().logger.error($input))
}
