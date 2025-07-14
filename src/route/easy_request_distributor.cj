package easyapi.route

class EasyRequestHandler <: HttpRequestHandler {
    private let _handlerNodes: Map<String, Node<EasyHandler>> = HashMap()
    private let _filters: ArrayList<EasyFilter> = ArrayList()
    let config = EasyConfig()

    func register(method: EasyRequestMethod, path: String, handler: EasyHandler): Unit {
        let m = method.toString()
        if (!_handlerNodes.contains(m)) {
            _handlerNodes[m] = Node<EasyHandler>()
        }

        _handlerNodes[m].addHandler(path, handler)
    }

    func wrapPath(p: String): String {
        if (p.startsWith("/")) {
            p
        } else {
            "/${p}"
        }
    }

    func unwrapPath(p: String): ?String {
        if (p.startsWith(config.basePath)) {
            if (p.size == config.basePath.size) {
                "/"
            } else {
                p[config.basePath.size..]
            }
        } else {
            None
        }
    }

    public func handle(ctx: HttpContext): Unit {
        let _ctx = EasyContext(ctx, config)

        if (!_filters.isEmpty()) {
            for (filter in _filters) {
                if (!filter.filter(_ctx)) {
                    _ctx.done() // 提交响应
                    return
                }
            }
        }

        let root = _handlerNodes.get(ctx.request.method)
        let handler: ?EasyHandler = if (let Some(r) <- root) {
            if (let Some(path) <- unwrapPath(ctx.request.url.path)) {
                let ret = r.getHandler(
                    path,
                    _ctx.req.setPathValue
                )
                ret[0]
            } else {
                None
            }
        } else {
            None
        }

        if (let Some(handler) <- handler) {
            handler(_ctx)
        } else { // 没有找到对应的处理器
            notfoundHandle(_ctx)
        }

        _ctx.done() // 提交响应
    }

    func addFilter(filter: EasyFilter) {
        _filters.add(filter)

        sortFilter() // 排序
    }

    func sortFilter() {
        if (_filters.size <= 1) {
            return
        }

        _filters.sortBy(stable: true, comparator: filterComparator)
    }
}

func notfoundHandle(ctx: EasyContext): Unit {
    let path = ctx.req.url.path
    ctx.res.statusCode = HttpStatusCode.STATUS_NOT_FOUND
    ctx.res.writeBody("[${path}] Not Found")
}

class EasyDistributor <: HttpRequestDistributor {
    private let _handler: EasyRequestHandler = EasyRequestHandler()

    public prop config: EasyConfig {
        get() {
            _handler.config
        }
    }

    EasyDistributor() {
    }

    public func distribute(_: String): HttpRequestHandler {
        _handler
    }

    func register(method: EasyRequestMethod, path: String, handler: EasyHandler): Unit {
        _handler.register(method, path, handler)
    }

    public func register(_: String, _: HttpRequestHandler): Unit {
        // TODO
    }

    func addFilter(filter: EasyFilter) {
        _handler.addFilter(filter)
    }

    func close() {
        config.close()
    }
}
