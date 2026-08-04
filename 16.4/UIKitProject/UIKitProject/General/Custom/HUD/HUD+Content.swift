//
//  HUD.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit
import SnapKit
import SwifterKnife


protocol HUDDismissable: AnyObject {
    /// 关闭弹窗并在动画结束后执行回调。
    func dismiss(completion: (() -> Void)?)
}

extension HUD {

    class ContentView: HUD.BaseView, HUDDismissable {
        /// 需要跟随键盘避让的输入视图，子类可按需重写。
        var theInputView: UIView? {
            nil
        }
        /// 是否订阅键盘高度变化，子类可按需重写。
        var subscribeKeyboardChangeFrameEvent: Bool {
            return false
        }
        /// 键盘弹出前内容容器的原始变换。
        private var originTransform: CGAffineTransform?

        /// 根据键盘位置移动或还原内容容器。
        @objc private func keyboardWillChangeFrame(_ notify: Notification) {
            guard let event = KeyboardEvent(notification: notify),
                  let view = theInputView else { return }
            let isPresented = event.isPresented
            
            if isPresented, originTransform != nil { return }
            if !isPresented, originTransform == nil { return }
            
            UIView.animate(withDuration: event.duration, delay: 0, options: event.options) {
                if isPresented {
                    if let _ = self.originTransform { return }
                    let crect = view.convert(view.bounds, to: nil)
                    let delta = event.endFrame.minY - crect.maxY - h10
                    guard delta < 0 else { return }
                    let transform = self.contentView.transform
                    self.originTransform = transform
                    self.contentView.transform = transform.translatedBy(x: 0, y: delta)
                } else {
                    guard let transform = self.originTransform else {
                        return
                    }
                    self.contentView.transform = transform
                    self.originTransform = nil
                }
            }
        }
        
        /// 是否允许点击内容区之外的背景关闭弹窗。
        var tapBackgroundToDismiss: Bool = false

        /// 在允许时响应背景触摸并关闭弹窗。
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard tapBackgroundToDismiss else { return }
            guard let touch = touches.first else { return }
            let point = touch.location(in: self)
            switch (self, point, event) {
            case self.contentView: break
            default:
                dismiss { }
            }
        }
        
        /// 创建遮罩背景和圆角内容容器，并按需监听键盘。
        internal override func setup() {
            super.setup()
            
            if subscribeKeyboardChangeFrameEvent {
                NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChangeFrame(_:)), name: UIApplication.keyboardWillChangeFrameNotification, object: nil)
            }
            
            backgroundColor = UIColor(gray: 0, alpha: 0.4)

            contentView = UIView().then {
                $0.layer.masksToBounds = true
                $0.layer.cornerRadius = 15.fit
                $0.backgroundColor = .white
                addSubview($0)
            }
        }
        
        /// 将弹窗覆盖到指定视图并执行显示动画。
        func show(on view: UIView) {
            frame = view.bounds
            view.addSubview(self)
            
            doAnimation(true) {
                
            }
        }
        /// 执行隐藏动画，完成后移除弹窗。
        func dismiss(completion: (() -> Void)?) {
            doAnimation(false) {
                completion?()
                self.removeFromSuperview()
            }
        }
        
        /// 执行显示或隐藏动画；基础实现直接结束，子类可重写。
        func doAnimation(_ show: Bool,
                         completion: @escaping () -> Void) {
            completion()
        }
        /// 承载弹窗实际内容的圆角容器。
        private(set) unowned var contentView: UIView!
    }
    
    enum Content {
        /// 在应用窗口上创建并显示指定类型的内容弹窗。
        static func show<T: HUD.ContentView>(
            topLevel: Bool = false,
            careteFactory: () -> T) {
            guard let window = HUD.window(topLevel: topLevel) else { return }
            if window.isHidden {
                Console.trace("HUD.show failed, window.isHidden = true")
                return
            }
            let view = careteFactory()
            view.show(on: window)
        }
    }
}
