//
//  UIFont+Add.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit
import SwifterKnife

extension UIFont {
    /// 适配后的 12 点中等字重字体。
    static var medium12: UIFont { .medium(12).fit }
    /// 适配后的 14 点中等字重字体。
    static var medium14: UIFont { .medium(14).fit }
    /// 适配后的 16 点中等字重字体。
    static var medium16: UIFont { .medium(16).fit }
    /// 适配后的 18 点中等字重字体。
    static var medium18: UIFont { .medium(18).fit }

    /// 适配后的 10 点常规字重字体。
    static var regular10: UIFont { .regular(10).fit }
    /// 适配后的 11 点常规字重字体。
    static var regular11: UIFont { .regular(11).fit }
    /// 适配后的 12 点常规字重字体。
    static var regular12: UIFont { .regular(12).fit }
    /// 适配后的 14 点常规字重字体。
    static var regular14: UIFont { .regular(14).fit }
    /// 适配后的 16 点常规字重字体。
    static var regular16: UIFont { .regular(16).fit }
    /// 适配后的 18 点常规字重字体。
    static var regular18: UIFont { .regular(18).fit }

    /// 适配后的 12 点系统字体。
    static var system12: UIFont {
        UIFont.systemFont(ofSize: 12).fit
    }
    /// 适配后的 14 点系统字体。
    static var system14: UIFont {
        UIFont.systemFont(ofSize: 14).fit
    }
    /// 适配后的 16 点系统字体。
    static var system16: UIFont {
        UIFont.systemFont(ofSize: 16).fit
    }
    /// 适配后的 18 点系统字体。
    static var system18: UIFont {
        UIFont.systemFont(ofSize: 18).fit
    }
    /// 适配后的 20 点系统字体。
    static var system20: UIFont {
        UIFont.systemFont(ofSize: 20).fit
    }
}
