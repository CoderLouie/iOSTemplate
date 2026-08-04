//
//  HUD+Action.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import Foundation
import UIKit
import SwifterKnife

protocol HUDActionAdded: HUDDismissable {
    /// 将按钮加入弹窗操作区，并可在前一个按钮后设置额外间距。
    func afterAddButton(_ button: UIControl, _ vOffset: CGFloat?)
    /// 弹窗关闭后的统一回调。
    var onDimiss: ((Any) -> Void)? { get set }
}
extension HUDActionAdded {
    /// 设置携带弹窗实例和按钮标记的关闭回调。
    func setOnDismiss(_ closure: @escaping (_ this: Self, _ tag: Int) -> Void) {
        self.onDimiss = { p in
            guard let info = p as? (Self, Int) else { return }
            closure(info.0, info.1)
        }
    }
    
    /// 关闭弹窗并依次触发本次完成回调和统一关闭回调。
    func dismiss(with tag: Int, completion: ((_ this: Self, _ tag: Int) -> Void)? = nil) {
        self.dismiss { [unowned self] in
            completion?(self, tag)
            self.onDimiss?((self, tag))
        }
    }
    
    /// 为按钮绑定点击事件并加入操作区。
    func _addAction(_ button: UIControl,
                    vOffset: CGFloat? = nil,
                    closure: @escaping (Self, UIControl) -> Void) -> UIControl {
        button.addTouchUpInsideClosure { [unowned self] sender, event in
            closure(self, sender)
        }
        afterAddButton(button, vOffset)
        return button
    }

    /// 添加点击后自动关闭弹窗的操作按钮。
    @discardableResult
    func addAction(_ button: UIControl,
                   vOffset: CGFloat? = nil,
                   closure: (() -> Void)? = nil) -> UIControl {
        _addAction(button, vOffset: vOffset) { this, sender in
            this.dismiss(with: sender.tag) { this, tag in
                closure?()
            }
        }
    }

    /// 添加点击后保留弹窗并回传弹窗实例的操作按钮。
    @discardableResult
    func addAction1(_ button: UIControl,
                    vOffset: CGFloat? = nil,
                    closure: @escaping (Self) -> Void) -> UIControl {
        _addAction(button, vOffset: vOffset) { this, _ in
            closure(this)
        }
    }

    /// 添加点击后关闭弹窗并回传弹窗和按钮的操作按钮。
    @discardableResult
    func addAction2(_ button: UIControl,
                    vOffset: CGFloat? = nil,
                    closure: @escaping (Self, UIControl) -> Void) -> UIControl {
        _addAction(button, vOffset: vOffset) { this, sender in
            this.dismiss(with: sender.tag) { this, tag in
                closure(this, sender)
            }
        }
    }
}


extension HUD {
    class ActionView: HUD.ContentView, HUDActionAdded {
        /// 弹窗顶部内容区的边距。
        var topContainerEdgeInset: UIEdgeInsets {
            .init(top: 28.fit, left: h20, bottom: 0, right: h20)
        }
        /// 弹窗底部操作区的边距。
        var bottomContainerEdgeInset: UIEdgeInsets {
            .init(top: h20, left: h20, bottom: h20, right: h20)
        }

        /// 创建操作弹窗的顶部内容区和底部按钮栈。
        override func setup() {
            super.setup()
            
            backgroundColor = UIColor(gray: 0, alpha: 0.4)
            
            let tInset = topContainerEdgeInset
            
            topContainer = VirtualView().then {
                contentView.addSubview($0)
                $0.snp.makeConstraints { make in
                    make.top.equalTo(tInset.top)
                    make.leading.equalTo(tInset.left)
                    make.trailing.equalTo(-tInset.right)
                }
            }
            let bInset = bottomContainerEdgeInset
            bottomContainer = .vertical.then {
                $0.alignment = .fill
                $0.distribution = .fillEqually
                $0.spacing = 6
                contentView.addSubview($0)
                $0.snp.makeConstraints { make in
                    make.top.equalTo(topContainer.snp.bottom).offset(bInset.top)
                    make.leading.equalTo(bInset.left)
                    make.trailing.equalTo(-bInset.right)
                    make.bottom.equalTo(-bInset.bottom)
                }
            }
        }
        /// 将按钮加入底部按钮栈，并按需设置自定义间距。
        func afterAddButton(_ button: UIControl, _ vOffset: CGFloat?) {
            if let space = vOffset,
                let last = bottomContainer.arrangedSubviews.last {
                bottomContainer.setCustomSpacing(space, after: last)
            }
            bottomContainer.addArrangedSubview(button)
        }
        /// 弹窗关闭后的统一回调。
        var onDimiss: ((Any) -> Void)?

        /// 承载标题或说明内容的顶部容器。
        private(set) unowned var topContainer: VirtualView!
        /// 按纵向排列操作按钮的底部容器。
        private(set) unowned var bottomContainer: UIStackView!
    }
     
}
