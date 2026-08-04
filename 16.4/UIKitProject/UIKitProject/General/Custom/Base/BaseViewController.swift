//
//  BaseViewController.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit

class BaseViewController: UIViewController {
    /// 执行项目统一的页面初始化流程。
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        Console.logFunc(whose: self)
        setupViews()
        setup()
    }
    /// 由子类创建视图树、稳定样式与基础约束。
    func setupViews() {}

    /// 由子类完成初始内容、数据与事件绑定。
    func setup() {}

    /// 深色页面统一使用浅色状态栏内容。
    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    } 

    /// 记录页面释放，便于排查生命周期。
    deinit {
        Console.log("\(type(of: self)) deinit")
    }
}


enum BarButtonItem {
    case close(_ target: UIViewController)
    case back(_ target: UIViewController)
    case image(_ name: String,
               _ target: UIViewController,
               _ selector: Selector)
    case title(_ text: String,
               _ target: UIViewController,
               _ selector: Selector)
    
    /// 根据枚举配置创建可复用的导航按钮控件。
    var button: UIControl {
        let btn = UIButton()
        switch self {
        case .close(let vc):
            btn.setImage(UIImage(named: "ic_close"), for: .normal)
            btn.addTarget(vc, action: #selector(UIViewController.closeBarButtonItemClicked), for: .touchUpInside)
        case .back(let vc):
            btn.setImage(UIImage(named: "ic_back"), for: .normal)
            btn.addTarget(vc, action: #selector(UIViewController.backBarButtonItemClicked), for: .touchUpInside)
        case let .image(imageName, vc, selector):
            btn.setImage(UIImage(named: imageName), for: .normal)
            btn.addTarget(vc, action: selector, for: .touchUpInside)
        case let .title(text, vc, selector):
            btn.titleLabel?.font = .semibold(16)
            btn.setTitle(text, for: .normal)
            btn.addTarget(vc, action: selector, for: .touchUpInside)
        }
        return btn
    }
    
    /// 当前配置是否为文字导航按钮。
    var isTitle: Bool {
        if case .title = self { return true }
        return false
    }
}
class CommonViewController: BaseViewController {
    /// 当前页面左侧的自定义导航按钮。
    private(set) var leftBarButton: UIControl?
    /// 当前页面右侧的自定义导航按钮。
    private(set) var rightBarButton: UIControl?

    /// 完成基础页面初始化后创建统一的自定义导航区域。
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationBar()
    }

    /// 左侧导航项；处于导航栈二级页面时默认显示返回按钮。
    var leftNavItem: BarButtonItem? {
        if navigationController?.viewControllers.count ?? 0 > 1 {
            return .back(self)
        }
        return nil
    }
    /// 右侧导航项，子类可按需重写。
    var rightNavItem: BarButtonItem? { return nil }
    /// 页面导航标题，子类可按需重写。
    var navTitle: String? { nil }

    /// 创建自定义导航按钮和标题；支持子类在扩展中动态重写。
    @objc dynamic func setupNavigationBar() {
        let navbarCenterY = Screen.safeAreaT + 22
        if let left = leftNavItem {
            leftBarButton = left.button.then {
                view.addSubview($0)
                $0.snp.makeConstraints { make in
                    make.centerY.equalTo(navbarCenterY)
                    make.leading.equalTo(h16)
                }
            }
        }
        if let right = rightNavItem {
            rightBarButton = right.button.then {
                view.addSubview($0)
                $0.snp.makeConstraints { make in
                    make.centerY.equalTo(navbarCenterY)
                    make.trailing.equalTo(-h16)
                }
            }
        }
        if let title = navTitle {
            UILabel().do {
                view.addSubview($0)
                $0.textColor = .white
                $0.font = .semibold(20).fit
                $0.text = title
                $0.snp.makeConstraints { make in
                    make.centerY.equalTo(navbarCenterY)
                    make.centerX.equalToSuperview()
                }
            }
        }
    }
    /// 记录通用页面释放，便于排查生命周期。
    deinit {
        Console.log("\(type(of: self)) deinit")
    }
}
