package easyapi.route

public interface EasyFilter {
    func filter(ctx: EasyContext): Bool // true则继续执行下一个filter，false则中断请求

    func order(): Int64 {
        return 0
    }
}
