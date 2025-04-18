package easyapi.route

internal import std.collection.*
internal import net.http.*
internal import std.io.*
internal import std.fs.*
internal import std.time.*
internal import encoding.url.*
internal import log.*
internal import logger.*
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
