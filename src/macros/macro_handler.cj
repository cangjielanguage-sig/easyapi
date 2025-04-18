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

public macro HeadMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)

    quote(
    let _ = getRouter().head($attrs, $name)
    $input
    )
}

public macro OptionsMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)

    quote(
    let _ = getRouter().options($attrs, $name)
    $input
    )
}

public macro PatchMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)

    quote(
    let _ = getRouter().patch($attrs, $name)
    $input
    )
}

public macro ReqMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)

    let m = HashSet<String>()
    var url = Token()

    for (token in attrs) {
        let val = token.value.toAsciiLower()
        let knd = token.kind
        if (knd != STRING_LITERAL && knd != IDENTIFIER) {
            continue
        }
        if (isRequestMethod(val)) {
            m.add(val)
            continue
        }
        if (knd == STRING_LITERAL) {
            url = token
        }
    }

    if (m.isEmpty()) {
        m.add("GET")
    }

    var registerHandler = Tokens()
    for (method in m) {
        let mth = Token(IDENTIFIER, method)
        registerHandler += quote(let _ = getRouter().$mth($url, $name)) + Token(NL, "\n")
    }

    quote(
    $registerHandler$input
    )
}
