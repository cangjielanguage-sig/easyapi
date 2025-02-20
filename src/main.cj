package easyapi

import easyapi.route.*
import easyapi.filter.*
import log.*

main(): Int64 {
    let router = EasyRoute()
    router.logger.level = LogLevel.DEBUG
    router.cache.tempDir = './temp'

    router.filter(OtherFilter())
    router.filter(EasyLoggerFilter())

    router.get("/", index)
    router.post("/hello/:name", hello)
    router.post("/file/upload/image", uploadImage)

    router.listen("0.0.0.0", 8080)

    return 0
}

class OtherFilter <: EasyFilter {
    public func filter(ctx: EasyContext): Bool {
        ctx.logger.debug("OtherFilter")

        ctx.subscribeResponse({
            ctx => ctx.logger.debug("OtherFilter::onResponse ${String.fromUtf8(ctx.readBody())}")
        })
        true
    }

    public func order(): Int64 {
        1
    }
}

func index(ctx: EasyContext): Unit {
    let v = ctx.req.params.get("check")
    if (let Some(p) <- v) {
        ctx.logger.debug("${p.getFirst()}")
    } else {
        ctx.logger.debug("index")
    }
    ctx.writeBody("index")
}

func hello(ctx: EasyContext): Unit {
    let name = ctx.req.getPathValue("name")

    // ctx.logger.debug("path.keysets ${ctx.req.pathValueKeys}")

    let params = ctx.req.params

    // ctx.logger.debug("params.keysets ${ctx.req.paramKeys}")

    if (let Some(n) <- name) {
        ctx.logger.debug("${n}")
        let date = params.get("date")
        ctx.writeBody("hello world, ${n}, since ${date?.getFirst()}")
    } else {
        ctx.logger.debug("hello")
        ctx.writeBody("hello world")
    }
}

func uploadImage(ctx: EasyContext): Unit {
    ctx.logger.debug("uploadImage ${ctx.req.bodySize}")

    let form = ctx.req.multipartForm
    for ((key, values) in form.values) {
        ctx.logger.debug("${key} = ${values}")
    }
    let fileReadBuffer = Array<Byte>(30, repeat: 0)
    for ((key, files) in form.files) {
        for (file in files) {
            try (f = file.open()) {
                let count = f.read(fileReadBuffer)
                ctx.logger.debug("${key} read_count: ${count} bytes: ${fileReadBuffer[..count]}")
            }
        }
    }
    ctx.writeBody("uploadImage")
}
