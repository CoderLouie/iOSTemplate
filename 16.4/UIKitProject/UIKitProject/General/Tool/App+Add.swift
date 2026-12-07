//
//  App+Add.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit
#if INTERNAL_DIAGNOSTICS
import SwifterKnifeDiagnostics
#endif

extension App {
    
    /// 在内部构建输出控制台日志，按需同步到屏幕日志。
    static func log(_ content: @autoclosure () -> String,
                    tag: String = "App",
                    toScreen: Bool = true) {
#if INTERNAL_DIAGNOSTICS
        let str = content()
        print("[\(tag)] \(str)")
        guard toScreen else { return }
        SKS.log(str, level: .normal, tags: [tag])
#endif
    }
    
    /// false表示正式环境，true表示测试服环境
    static var isDev: Bool {
#if DEVELOPMENT
        return true
#else
        return false
#endif
    }
    
    /// 表示当前构建是否编入内部诊断功能。
    static var logEnable: Bool {
#if INTERNAL_DIAGNOSTICS
        true
#else
        false
#endif
    }
    /// 是否是我们平常开发写代码的调试模式
    static var isCoding: Bool {
#if DEVELOPMENT
#if DEBUG
        return true
#else
        return false
#endif
#else
        return false
#endif
    }

    /// 读取当前环境的 App Store 数字 ID，创建商店记录后可在 Info.plist 填写。
    static var appID: String {
        Bundle.main.object(forInfoDictionaryKey: "AppStoreID") as? String ?? ""
    }
}
