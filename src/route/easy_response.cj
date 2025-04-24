package easyapi.route

public class EasyResponse <: Resource {
    private let _req: EasyRequest
    private let _config: EasyConfig

    private var _statusCode: UInt16 = HttpStatusCode.STATUS_OK
    private var _responseBody: ?ByteBuffer = None
    private var _responseStream: ?InputStream = None
    private var _headers: Map<String, String> = HashMap()

    private var _isClosed: Bool = false

    ~init() {
        _headers.clear()
        _responseBody?.clear()
        _responseBody = None
    }

    public func close(): Unit {
        _headers.clear()
        _responseBody?.clear()
        _responseBody = None
    }

    public func isClosed(): Bool {
        _isClosed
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

    EasyResponse(req: EasyRequest, config: EasyConfig) {
        this._req = req
        this._config = config
    }

    public func writeBody(str: String): This {
        writeBody(str.toArray())
    }

    func initResponseBody() {
        _responseStream = None
        if (_responseBody.isNone()) {
            _responseBody = ByteBuffer()
        }
    }

    public func writeBody(buf: Array<Byte>): This {
        initResponseBody()
        _responseBody?.write(buf)
        this
    }

    public func overwriteBody(str: String): This {
        overwriteBody(str.toArray())
    }

    public func overwriteBody(buf: Array<Byte>): This {
        initResponseBody()
        _responseBody?.clear()
        _responseBody?.write(buf)
        this
    }

    public func writeJSON(str: String): This {
        writeJSON(str.toArray())
    }

    public func writeJSON(buf: Array<Byte>): This {
        initResponseBody()
        _responseBody?.clear()
        _responseBody?.write(buf)
        setHeader("Content-Type", "application/json;charset=UTF-8")
        this
    }

    public func writeStream(input: InputStream): This {
        _responseBody?.clear()
        _responseBody = None
        _responseStream = input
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

    func build(builder: HttpResponseBuilder): HttpResponseBuilder {
        builder.status(_statusCode)
        for ((k, v) in _headers) {
            builder.header(k, v)
        }
        if (let Some(stream) <- _responseStream) {
            builder.body(stream)
        } else if (let Some(body) <- _responseBody) {
            builder.body(body)
        }
        builder
    }
}
