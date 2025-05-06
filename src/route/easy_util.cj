package easyapi.route

internal import std.collection.*
internal import stdx.net.http.*
internal import std.io.*
internal import std.fs.*
internal import std.time.*
internal import stdx.encoding.url.*
internal import stdx.log.*
internal import stdx.logger.*
internal import std.console.Console
internal import multipart.*
internal import http_router.*
internal import easyapi.util.*

func filterComparator(r1: EasyFilter, r2: EasyFilter) {
    if (r1.order() > r2.order()) {
        GT
    } else if (r2.order() > r1.order()) {
        LT
    } else {
        EQ
    }
}
