package easyapi.route

var globalLogger: Logger = SimpleLogger(Console.stdOut)

public class EasyRoute {
    private var _server: ?Server = None
    private var _distributor: EasyDistributor = EasyDistributor()
    private var _basePath: String = "/"

    private prop server: Server {
        get() {
            _server.getOrThrow()
        }
    }

    ~init() {
        _distributor.close()
    }

    public mut prop logger: Logger {
        get() {
            globalLogger
        }
        set(value) {
            globalLogger = value
        }
    }

    public prop cache: EasyCache {
        get() {
            _distributor.cache
        }
    }

    public mut prop basePath: String {
        get() {
            _basePath
        }
        set(v) {
            let val = v.trimAscii()
            _basePath = if (val.isEmpty()) {
                "/"
            } else {
                val
            }
        }
    }

    public EasyRoute() {
    }

    func wrapPath(p: String): String {
        resolveRouterPath(basePath + p)
    }

    public func get(path: String, handler: EasyHandler): This {
        this._distributor.register(EasyRequestMethod.GET, wrapPath(path), handler)
        this
    }

    public func post(path: String, handler: EasyHandler): This {
        this._distributor.register(EasyRequestMethod.POST, wrapPath(path), handler)
        this
    }

    public func put(path: String, handler: EasyHandler): This {
        this._distributor.register(EasyRequestMethod.PUT, wrapPath(path), handler)
        this
    }

    public func delete(path: String, handler: EasyHandler): This {
        this._distributor.register(EasyRequestMethod.DELETE, wrapPath(path), handler)
        this
    }

    public func head(path: String, handler: EasyHandler): This {
        this._distributor.register(EasyRequestMethod.HEAD, wrapPath(path), handler)
        this
    }

    public func options(path: String, handler: EasyHandler): This {
        this._distributor.register(EasyRequestMethod.OPTIONS, wrapPath(path), handler)
        this
    }

    public func patch(path: String, handler: EasyHandler): This {
        this._distributor.register(EasyRequestMethod.PATCH, wrapPath(path), handler)
        this
    }

    public func filter(f: EasyFilter): This {
        this._distributor.addFilter(f)
        this
    }

    public func listen(host: String, port: UInt16) {
        _server = ServerBuilder().addr(host).port(port).distributor(_distributor).build()
        logger.info("listening on ${host}:${port}")
        server.serve()
    }
}
