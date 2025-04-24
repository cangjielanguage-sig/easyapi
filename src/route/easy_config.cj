package easyapi.route

public class EasyConfig {
    public var tempDir: String = "./easy_temp"
    private var _basePath: String = "/"

    public mut prop basePath: String {
        get() {
            _basePath
        }
        set(v) {
            let val = resolveRouterPath(v.trimAscii())
            _basePath = if (val.isEmpty()) {
                "/"
            } else if (val.startsWith("/")) {
                val
            } else {
                "/${val}"
            }
        }
    }

    func close() {
        if (exists(tempDir)) {
            remove(tempDir, recursive: true)
        }
    }
}
