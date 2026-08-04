//
//  HUD.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit

enum HUD {
    /// HUD 默认使用的应用关键窗口。
    static var window: UIWindow? {
//        UIApplication.shared.delegate?.window ?? nil
        Screen.keyWindow
    }
    /// 返回 HUD 所使用的窗口；当前实现不区分普通层级和顶层。
    static func window(topLevel: Bool = false) -> UIWindow? {
//        if topLevel, !adWindow.isHidden { return adWindow }
//        return UIApplication.shared.delegate?.window ?? nil
        Screen.keyWindow
    }
    class BaseView: UIView {
        /// 使用代码创建 HUD 视图并触发统一配置入口。
        override init(frame: CGRect) {
            super.init(frame: frame)
            setup()
        }
        /// 禁止通过 Storyboard 或 XIB 解码创建 HUD 视图。
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        /// 由子类重写以创建 HUD 内容、样式和约束。
        func setup () {}
        /// 记录 HUD 视图释放，便于排查生命周期。
        deinit {
            Console.log("\(type(of: self)) deinit")
        }
    }
}

