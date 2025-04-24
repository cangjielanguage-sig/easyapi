package easyapi.route

public class EasyContext {
    private let _ctx: HttpContext
    private let _userData: EasyUserData = EasyUserData()
    private let _req: EasyRequest
    private let _res: EasyResponse

    private let config: EasyConfig

    private let _respHooks: ArrayStack<ResponseHook> = ArrayStack()

    ~init() {
        _userData.close()
        _req.close()
        _res.close()
        _respHooks.clear()
    }

    public prop req: EasyRequest {
        get() {
            _req
        }
    }

    public prop res: EasyResponse {
        get() {
            _res
        }
    }

    public prop logger: Logger {
        get() {
            globalLogger
        }
    }

    public prop userDataKeys: HashSet<String> {
        get() {
            _userData.keysets
        }
    }

    public EasyContext(ctx: HttpContext, _config: EasyConfig) {
        _ctx = ctx
        config = _config
        _req = EasyRequest(ctx.request, _config)
        _res = EasyResponse(_req, _config)
    }

    public func setUserValue(key: String, value: Any) {
        _userData.set(key, value)
    }

    public func getUserValue(key: String): ?Any {
        _userData.get(key)
    }

    func done() {
        _res.build(_ctx.responseBuilder).build()

        while (let Some(hook) <- _respHooks.remove()) {
            hook(this)
        }

        _req.close()
    }

    public func subscribeResponse(hook: ResponseHook): Unit {
        _respHooks.add(hook)
    }
}
