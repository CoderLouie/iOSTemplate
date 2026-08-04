//
//  App+Add.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit

extension App {
    
    static func log(_ content: @autoclosure () -> String,
                    tag: String = "App",
                    toScreen: Bool = true) {
        guard logEnable else { return }
        let str = content()
        print("[\(tag)] \(str)")
        guard toScreen else { return }
        SKS.log(str, level: .normal, tags: [tag])
    }
    
    /// false表示正式环境，true表示测试服环境
    static var isDev: Bool {
#if DEVELOPMENT
        return true
#else
        return false
#endif
    }
    
    /// 用于Release环境输出日志(true), 正式包需设置为false
    static var logEnable: Bool {
        return true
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
    
    
    static let devAppID = "6744311148"
    static let disAppID = "6667106950"
    
    static var appID: String {
#if DEVELOPMENT
        return devAppID
#else
        return disAppID
#endif
    }
    
    static var devBundleId: String {
        "com.go.clean.easily"
    }
    static var disBundleId: String {
        "com.efficient.sweep.go"
    }
    static var bundleId: String {
#if DEVELOPMENT
        return devBundleId
#else
        return disBundleId
#endif
    }
}


