//
//  HUD+Loading.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit

// MARK: - Loading
fileprivate protocol LoadingAction {
    /// 显示加载视图。
    func show()
    /// 关闭并移除加载视图。
    func dismiss()
}
extension LoadingAction where Self: UIView {
    /// 默认显示实现无需额外动画。
    func show() {}
    /// 默认关闭实现直接从父视图移除。
    func dismiss() { removeFromSuperview() }
}
fileprivate typealias LoadingViewAction = LoadingAction & UIView


#if canImport(Lottie)
import Lottie
#endif
extension HUD {
    
    fileprivate class IndicatorLoading: UIView, LoadingAction {
        /// 创建带模糊背景的系统菊花加载视图。
        convenience init(blurStyle: UIBlurEffect.Style, indicatorStyle: UIActivityIndicatorView.Style) {
            self.init(frame: UIScreen.main.bounds)
            let blurView = UIVisualEffectView(effect: UIBlurEffect(style: blurStyle)).then {
                $0.layer.cornerRadius = 3.fit
                $0.layer.masksToBounds = true
                addSubview($0)
                $0.snp.makeConstraints { make in
                    make.center.equalToSuperview()
                }
            }
            
            UIActivityIndicatorView(style: indicatorStyle).do {
                $0.color = UIColor(gray: 0, alpha: 0.7)
                $0.startAnimating()
                blurView.contentView.addSubview($0)
                $0.snp.makeConstraints {
                    let margin = 25.fit
                    $0.edges.equalTo(UIEdgeInsets(top: margin, left: margin, bottom: margin, right: margin))
                }
            }
        }
    }
    
    
    fileprivate class LottieLoading: UIView, LoadingAction {
        /// 从 Loading.bundle 读取指定动画并创建全屏加载视图。
        convenience init?(_ filePath: String) {
            guard let bundlePath = Bundle.main.path(forResource: "Loading", ofType: "bundle"),
                  let bundle = Bundle(path: bundlePath),
                  let animPath = bundle.path(forResource: filePath, ofType: "json") else {
                return nil
            }
            self.init(frame: UIScreen.main.bounds)
            backgroundColor = UIColor(gray: 0, alpha: 0.6)
            
            #if canImport(Lottie)
            LottieAnimationView(filePath: animPath).do {
                $0.loopMode = .loop
                $0.contentMode = .scaleAspectFill
                addSubview($0)
                $0.snp.makeConstraints { make in
                    make.center.equalToSuperview()
                    make.width.height.equalTo(50.fit)
                }
                $0.play()
            }
            #endif
        }
        /// 通过渐显动画显示加载视图。
        func show() {
            alpha = 0
            UIView.animate(withDuration: 0.25) {
                self.alpha = 1.0
            }
        }
        /// 通过渐隐动画关闭并移除加载视图。
        func dismiss() {
            UIView.animate(withDuration: 0.25) {
                self.alpha = 0.0
            } completion: { _ in
                self.removeFromSuperview()
            }
        }
    }
    
    
    fileprivate class BuiltlnLoading: UIView, LoadingAction {
        /// 创建项目内置旋转图标样式的加载视图。
        override init(frame: CGRect) {
            super.init(frame: UIScreen.main.bounds)
            backgroundColor = UIColor(gray: 0, alpha: 0.6)
            let boxView = UIView().then {
                $0.layer.masksToBounds = true
                $0.layer.cornerRadius = 15.fit
                $0.backgroundColor = .white
                addSubview($0)
                $0.snp.makeConstraints { make in
                    make.center.equalToSuperview()
                    make.width.height.equalTo(100.fit)
                }
            }
            LoadingView().do {
                boxView.addSubview($0)
                $0.snp.makeConstraints { make in
                    make.center.equalToSuperview()
                }
                $0.startLoading()
            }
        }
        /// 禁止通过 Storyboard 或 XIB 解码创建加载视图。
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
    }
    
    
    enum Loading {
        enum Style {
            case lottie
            case indicator(UIActivityIndicatorView.Style = .large, blur: UIBlurEffect.Style = .light)
            case builtln
        }
        /// 当前正在显示的加载视图，使用弱引用避免额外持有。
        private static weak var previousLoadingView: LoadingViewAction?
        
        /// topLevel为true表示显示级别和订阅页一样
        static func show(_ style: Style = .builtln, topLevel: Bool = false) {
            guard let window = HUD.window(topLevel: topLevel) else { return }
            let loadingView: LoadingViewAction
            
            switch style {
            case .builtln:
                loadingView = BuiltlnLoading()
            case .lottie:
                guard let view = LottieLoading("data") else { return }
                loadingView = view
            case let .indicator(indicatorStyle, blur: blurStyle):
                loadingView = IndicatorLoading(blurStyle: blurStyle, indicatorStyle: indicatorStyle)
            }
            
            previousLoadingView?.removeFromSuperview()
            window.addSubview(loadingView)
            loadingView.show()
            previousLoadingView = loadingView
        }
        /// 关闭当前加载视图并清空引用。
        static func dismiss() {
            previousLoadingView?.dismiss()
            previousLoadingView = nil
        }
        /// 当前是否存在正在显示的加载视图。
        static var isShowing: Bool {
            previousLoadingView != nil
        }
    }
}
