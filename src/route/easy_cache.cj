package easyapi.route

public class EasyCache {
    public var tempDir: String = "./easy_temp"

    func close() {
        if (exists(tempDir)) {
            remove(tempDir, recursive: true)
        }
    }
}
