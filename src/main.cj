package easyapi

import easyapi.route.*
import easyapi.filter.*
import easyapi.macros.*
import stdx.log.*

@EasyApiMain
main(): Int64 {
    let router = getRouter()
    router.config.basePath = "/api"
    router.logger.level = LogLevel.DEBUG
    router.config.tempDir = './temp'

    @FilterMapping(OtherFilter())

    router.listen("0.0.0.0", 8080)

    return 0
}

@FilterMapping
class OtherFilter <: EasyFilter {
    public func filter(ctx: EasyContext): Bool {
        @Debug("OtherFilter")

        ctx.subscribeResponse({
            ctx => @Debug("OtherFilter::onResponse ${String.fromUtf8(ctx.res.readBody())}")
        })
        true
    }

    public func order(): Int64 {
        1
    }
}

@RouterGroup["/test"](
    @GetMapping["/"]
    func index(ctx: EasyContext): Unit {
        let v = ctx.req.params.get("check")
        if (let Some(p) <- v) {
            @Debug("${p.getFirst()}")
        } else {
            @Debug("index")
        }
        ctx.res.writeBody("index")
    }
    
    @RouterGroup["/hello/"](
        @PostMapping["/"+":name"]
        func hello(ctx: EasyContext): Unit {
            let name = ctx.req.getPathValue("name")

            let params = ctx.req.params

            if (let Some(n) <- name) {
                @Debug("${n}")
                let date = params.get("date")
                ctx.res.writeBody("hello world, ${n}, since ${date?.getFirst()}")
            } else {
                @Debug("hello")
                ctx.res.writeBody("hello world")
            }
        }
    )

    @PostMapping["/file/upload/image"]
    func uploadImage(ctx: EasyContext): Unit {
        @Debug("uploadImage ${ctx.req.bodySize}")

        let form = ctx.req.multipartForm
        for ((key, values) in form.values) {
            @Debug("${key} = ${values}")
        }
        let fileReadBuffer = Array<Byte>(30, repeat: 0)
        for ((key, files) in form.files) {
            for (file in files) {
                try (f = file.open()) {
                    let count = f.read(fileReadBuffer)
                    @Debug("${key} read_count: ${count} bytes: ${fileReadBuffer[..count]}")
                }
            }
        }
        ctx.res.writeBody("uploadImage")
    }
)
