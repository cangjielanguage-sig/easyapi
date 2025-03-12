macro package easyapi.macros

func getHandlerName(input: Tokens): Token {
    if (let Some(f) <- (parseDecl(input) as FuncDecl)) {
        f.identifier
    } else {
        throw Exception("仅支持EasyHandler类型函数")
    }
}

public macro GetMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)
    quote(
    let _ = getRouter().get($attrs, $name)
    $input
    )
}

public macro PostMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)

    quote(
    let _ = getRouter().post($attrs, $name)
    $input
    )
}

public macro PutMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)

    quote(
    let _ = getRouter().put($attrs, $name)
    $input
    )
}

public macro DeleteMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)

    quote(
    let _ = getRouter().delete($attrs, $name)
    $input
    )
}
