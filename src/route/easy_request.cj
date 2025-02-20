package easyapi.route

const BODY_EOF: Int64 = -1

public class EasyRequest <: Resource {
    private let _req: HttpRequest
    private let _url: URL
    private let _method: String
    private let _remoteAddr: String
    private let _headers: HttpHeaders
    private let _trailers: HttpHeaders
    private let _bodySize: Int64
    private let _bodyBuffer: ?ByteBuffer
    private let _bodyInputStream: ?InputStream
    private let _params: EasyParams
    private let _pathData: EasyUserData = EasyUserData()

    private let _cache: EasyCache
    private var _multipartReader: ?MulitpartReader<ByteBuffer> = None

    private var _isClosed: Bool = false

    ~init() {
        _params.close()
        _pathData.close()
        _bodyBuffer?.clear()
        _multipartReader?.close()
    }

    public func close(): Unit {
        _params.close()
        _pathData.close()
        _bodyBuffer?.clear()
        _multipartReader?.close()
    }

    public func isClosed(): Bool {
        _isClosed
    }

    public prop url: URL {
        get() {
            _url
        }
    }

    public prop method: String {
        get() {
            _method
        }
    }

    public prop remoteAddr: String {
        get() {
            _remoteAddr
        }
    }

    public prop headers: HttpHeaders {
        get() {
            _headers
        }
    }

    public prop trailers: HttpHeaders {
        get() {
            _trailers
        }
    }

    public prop bodySize: Int64 {
        get() {
            if (isEOF) {
                return 0
            }
            _bodySize
        }
    }

    public prop isEOF: Bool {
        get() {
            return _bodySize == BODY_EOF
        }
    }

    public prop params: EasyParams {
        get() {
            _params
        }
    }

    public prop multipartForm: MulitpartForm {
        get() {
            if (_multipartReader.isNone()) {
                readFormData()
            }
            _multipartReader.getOrThrow().form
        }
    }

    public prop isFormData: Bool {
        get() {
            _headers.getFirst(RequestHeaderContentType)?.contains(RequestHeaderContentTypeFormData) ?? false
        }
    }

    public prop isURLEncoded: Bool {
        get() {
            _headers.getFirst(RequestHeaderContentType)?.contains(RequestHeaderContentTypeURLEncoded) ?? false
        }
    }

    public prop pathValueKeys: HashSet<String> {
        get() {
            _pathData.keysets
        }
    }

    public prop paramKeys: HashSet<String> {
        get() {
            _params.keysets
        }
    }

    EasyRequest(req: HttpRequest, cache: EasyCache) {
        _req = req

        _url = req.url
        _method = req.method
        _remoteAddr = req.remoteAddr
        _headers = req.headers
        _trailers = req.trailers
        _cache = cache
        _bodySize = req.bodySize ?? BODY_EOF

        if (_bodySize == BODY_EOF) {
            _bodyBuffer = None
            _bodyInputStream = None
        } else {
            _bodyBuffer = ByteBuffer()
            _bodyInputStream = req.body
        }

        _params = EasyParams(_url.query ?? "")
    }

    public func readBody(): Array<Byte> {
        if (isFormData) {
            return []
        }
        if (isURLEncoded) {
            return []
        }
        if (let Some(buf) <- _bodyBuffer) {
            if (buf.length != _bodySize) {
                readBody(buf)
            }
            buf.bytes()
        } else {
            []
        }
    }

    func readBody(buf: OutputStream) {
        if (let Some(input) <- _bodyInputStream) {
            const bufferSize = 8192
            let buffer = Array<Byte>(bufferSize, {_ => 0})
            while (true) {
                let readCount = input.read(buffer)
                if (readCount <= 0) {
                    break
                }
                buf.write(buffer[0..readCount])
            }
            buf.flush()
        }
    }

    func readFormData() {
        if (!isFormData) {
            return
        }
        if (let (Some(input), Some(bodyBuffer)) <- (_bodyInputStream, _bodyBuffer)) {
            let contentType = _headers.get(RequestHeaderContentType)
            var boundary = Array<Byte>()
            for (row in contentType) {
                if (row.contains(RequestHeaderContentTypeFormData) && row.contains("boundary=")) {
                    if (let Some(idx) <- row.indexOf("boundary=")) {
                        boundary = row[idx + "boundary=".size..].toArray()
                    }
                    break
                }
            }
            if (boundary.size == 0) {
                throw Exception("missing boundary in Form Data")
            }

            readBody(bodyBuffer)

            let reader = MulitpartReader(bodyBuffer, boundary, 10 << 20)
            reader.tempDir = _cache.tempDir
            _multipartReader = reader
        }
    }

    func setPathValue(key: String, value: String) {
        _pathData.set(key, value)
    }

    public func getPathValue(key: String): ?String {
        _pathData.get<String>(key)
    }
}
