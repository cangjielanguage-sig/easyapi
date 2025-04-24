package easyapi.route

var globalLogger: Logger = SimpleLogger(Console.stdOut)

public class EasyRoute {
    private var _server: ?Server = None
    private var _distributor: EasyDistributor = EasyDistributor()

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

    public prop config: EasyConfig {
        get() {
            _distributor.config
        }
    }

    public EasyRoute() {
    }

    func wrapPath(p: String): String {
        p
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
