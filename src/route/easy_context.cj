package easyapi.route

public class EasyContext {
    private let _ctx: HttpContext
    private let _userData: EasyUserData = EasyUserData()
    private let _req: EasyRequest

    private let cache: EasyCache

    private var _statusCode: UInt16 = HttpStatusCode.STATUS_OK
    private var _responseBody: ?ByteBuffer = None
    private var _headers: Map<String, String> = HashMap()

    private let _respHooks: ArrayStack<ResponseHook> = ArrayStack()

    ~init() {
        _userData.close()
        _req.close()
        _headers.clear()
        _respHooks.clear()
        _responseBody?.clear()
        _responseBody = None
    }

    public prop req: EasyRequest {
        get() {
            _req
        }
    }

    public prop logger: Logger {
        get() {
            globalLogger
        }
    }

    public mut prop statusCode: UInt16 {
        get() {
            _statusCode
        }
        set(value) {
            _statusCode = value
        }
    }

    public prop headers: Map<String, String> {
        get() {
            _headers
        }
    }

    public prop userDataKeys: HashSet<String> {
        get() {
            _userData.keysets
        }
    }

    public EasyContext(ctx: HttpContext, _cache: EasyCache) {
        _ctx = ctx
        cache = _cache
        _req = EasyRequest(ctx.request, _cache)
    }

    public func setUserValue(key: String, value: Any) {
        _userData.set(key, value)
    }

    public func getUserValue(key: String): ?Any {
        _userData.get(key)
    }

    public func writeBody(str: String): This {
        writeBody(str.toArray())
    }

    public func writeBody(buf: Array<Byte>): This {
        if (_responseBody.isNone()) {
            _responseBody = ByteBuffer()
        }
        _responseBody?.write(buf)
        this
    }

    public func overwriteBody(str: String): This {
        overwriteBody(str.toArray())
    }

    public func overwriteBody(buf: Array<Byte>): This {
        if (_responseBody.isNone()) {
            _responseBody = ByteBuffer()
        }
        _responseBody?.clear()
        _responseBody?.write(buf)
        this
    }

    public func addHeader(key: String, val: String): This {
        _headers[key] = if (let Some(src) <- _headers.get(key)) {
            src + ", " + val
        } else {
            val
        }
        this
    }

    public func setHeader(key: String, val: String): This {
        _headers[key] = val
        this
    }

    public func delHeader(key: String): This {
        _headers.remove(key)
        this
    }

    public func readBody(): Array<Byte> {
        if (let Some(body) <- _responseBody) {
            body.bytes()
        } else {
            []
        }
    }

    func done() {
        let builder = _ctx.responseBuilder
        builder.status(_statusCode)
        if (let Some(body) <- _responseBody) {
            builder.body(body)
        }
        for ((k, v) in _headers) {
            builder.header(k, v)
        }
        builder.build()

        while (let Some(hook) <- _respHooks.remove()) {
            hook(this)
        }

        _req.close()
    }

    public func subscribeResponse(hook: ResponseHook): Unit {
        _respHooks.add(hook)
    }
}
