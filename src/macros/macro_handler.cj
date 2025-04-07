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

public macro ReqMapping(attrs: Tokens, input: Tokens): Tokens {
    let name = getHandlerName(input)

    let m = HashSet<String>()
    var url = Token()

    for (token in attrs) {
        let val = token.value
        let knd = token.kind
        if (knd != STRING_LITERAL && knd != IDENTIFIER) {
            continue
        }
        println("kind: ${knd} value: ${val}")
        if (val == "GET" || val == "POST" || val == "PUT" || val == "DELETE") {
            m.add(token.value.toAsciiLower())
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
