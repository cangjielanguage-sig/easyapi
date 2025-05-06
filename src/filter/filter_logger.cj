package easyapi.filter

internal import easyapi.route.*
internal import stdx.log.*
internal import std.time.*
internal import std.collection.*

public class EasyLoggerFilter <: EasyFilter {
    public func filter(ctx: EasyContext): Bool {
        let requestPath = ctx.req.url.path
        let method = ctx.req.method
        let ip = ctx.req.remoteAddr
        let query = ctx.req.url.query
        let headers = HashMap<String, ArrayList<String>>()

        for ((k, v) in ctx.req.headers) {
            headers[k] = ArrayList(v)
        }

        let queryInfo = if (let Some(q) <- query) {
            "${q}"
        } else {
            ""
        }

        let bodyInfo = if ("POST" == method) {
            let body = ctx.req.readBody()
            if (ctx.req.isFormData) {
                "FORM-DATA"
            } else {
                "${String.fromUtf8(body)}"
            }
        } else {
            ""
        }

        ctx.logger.debug("[${method}]-[${requestPath}]-IP-[${ip}]-Headers-[${headers}]")
        if (!queryInfo.isEmpty()) {
            ctx.logger.debug("[${method}]-[${requestPath}]-IP-[${ip}]-Query-[${queryInfo}]")
        }
        if (!bodyInfo.isEmpty()) {
            ctx.logger.debug("[${method}]-[${requestPath}]-IP-[${ip}]-Body-[${bodyInfo}]")
        }

        ctx.subscribeResponse(
            {
                ctx => ctx.logger.debug("DEBUG LoggerFilter::onResponse ${String.fromUtf8(ctx.res.readBody())}")
            })

        true
    }
}
