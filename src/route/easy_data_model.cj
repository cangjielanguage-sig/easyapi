package easyapi.route

const ParamsNoValue = true
const ParamsHasValue = false

public class EasyUserData <: Resource {
    private let data: HashMap<String, Any> = HashMap()

    private var _isClosed: Bool = false

    public prop datas: HashMap<String, Any> {
        get() {
            data.clone()
        }
    }

    public prop keysets: HashSet<String> {
        get() {
            let ret = HashSet<String>()
            ret.add(all: data.keys())
            ret
        }
    }

    public func set(key: String, val: Any) {
        data[key] = val
    }

    public func get<T>(key: String): ?T {
        if (let Some(v) <- data.get(key)) {
            return v as T
        }
        None
    }

    public func isClosed(): Bool {
        _isClosed
    }

    public func close(): Unit {
        data.clear()
    }

    ~init() {
        data.clear()
    }
}

public class EasyParamsValues <: Resource {
    var data: ArrayList<EasyParamsValue> = ArrayList()

    private var _isClosed: Bool = false

    public prop values: Array<EasyParamsValue> {
        get() {
            data.toArray()
        }
    }

    func add(value: EasyParamsValue) {
        data.add(value)
    }

    public func getFirst(): ?String {
        if (data.isEmpty()) {
            None
        } else {
            let v = data[0]
            if (v.noValue) {
                None
            } else {
                v.value
            }
        }
    }

    public func getLast(): ?String {
        if (data.isEmpty()) {
            None
        } else {
            let v = data[data.size - 1]
            if (v.noValue) {
                None
            } else {
                v.value
            }
        }
    }

    public func isClosed(): Bool {
        _isClosed
    }

    public func close(): Unit {
        data.clear()
    }

    ~init() {
        data.clear()
    }
}

public class EasyParamsValue {
    public let value: String
    public let noValue: Bool

    init(value: String, noValue: Bool) {
        this.value = value
        this.noValue = noValue
    }
}

public class EasyParams <: Resource {
    private let _params: Map<String, EasyParamsValues> = HashMap()
    private var _buf: Array<Byte>

    private var _isClosed: Bool = false

    public prop size: Int64 {
        get() {
            _params.size
        }
    }

    public prop keysets: HashSet<String> {
        get() {
            HashSet(_params.keys())
        }
    }

    init(s: String) {
        _buf = s.toArray()
        parse(_buf)
    }

    func reset() {
        _params.clear()
    }

    func parse(buf: Array<Byte>) {
        reset()

        let scanner = ParamsScanner(buf)
        for ((key, value) in scanner) {
            if (key.isEmpty() && value.value.isEmpty()) {
                continue
            }
            let values = _params.get(key) ?? EasyParamsValues()
            values.add(value)
            _params[key] = values
        }
    }

    public func get(key: String): ?EasyParamsValues {
        _params.get(key)
    }

    public func isClosed(): Bool {
        _isClosed
    }

    public func close() {
        for ((_, v) in _params) {
            v.close()
        }
        _params.clear()
    }

    ~init() {
        for ((_, v) in _params) {
            v.close()
        }
        _params.clear()
    }
}

class ParamsScanner <: Iterator<(String, EasyParamsValue)> {
    private var _buf: Array<Byte>

    init(buf: Array<Byte>) {
        _buf = buf
    }

    public func next(): ?(String, EasyParamsValue) {
        if (_buf.isEmpty()) {
            return None
        }

        var noValue = ParamsHasValue
        var isKey = true
        let key = ByteBuffer()
        var k = 0
        for (i in 0.._buf.size) {
            let c = _buf[i]
            if (c == b'=') {
                if (isKey) {
                    isKey = false
                    key.write(_buf[..i])
                    k = i + 1
                }
            } else if (c == b'&') {
                let value = if (isKey) {
                    key.write(_buf[..i])
                    noValue = ParamsNoValue
                    ""
                } else {
                    String.fromUtf8(_buf[k..i])
                }
                _buf = _buf[i + 1..]
                return (String.fromUtf8(key.bytes()), EasyParamsValue(value, noValue))
            }
        }

        let value = if (isKey) {
            key.write(_buf)
            noValue = ParamsNoValue
            ""
        } else {
            String.fromUtf8(_buf[k..])
        }

        _buf = []
        return (String.fromUtf8(key.bytes()), EasyParamsValue(value, noValue))
    }
}
