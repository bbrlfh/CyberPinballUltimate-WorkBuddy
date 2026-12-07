import Foundation

/// 侧载/自签环境下拿不到 Xcode 控制台，这里捕获 ObjC 异常并落到 UserDefaults，
/// 下次打开 App 在「设置」页底部可以直接看到上一次的崩溃原因。
/// 只捕获 NSException；Swift 层面的致命错误仍需要崩溃日志，避免误装信号处理器导致二次崩溃。
final class CrashDiagnostics {
    private static let storageKey = "cp.lastCrashReport"

    static func install() {
        NSSetUncaughtExceptionHandler { exception in
            let symbols = exception.callStackSymbols.prefix(10).joined(separator: "\n")
            let report = """
            时间: \(Date())
            异常: \(exception.name.rawValue)
            原因: \(exception.reason ?? "未知")
            调用栈:
            \(symbols)
            """
            // C 函数指针不能捕获上下文，这里必须用字面 key。
            UserDefaults.standard.set(report, forKey: "cp.lastCrashReport")
        }
    }

    static var lastReport: String? {
        UserDefaults.standard.string(forKey: storageKey)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}
