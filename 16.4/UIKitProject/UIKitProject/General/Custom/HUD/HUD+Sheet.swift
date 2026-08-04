//
//  HUD+Sheet.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit

extension HUD {
    class SheetView: HUD.ActionView {
        /// 底部操作区边距，并额外避让安全区。
        override var bottomContainerEdgeInset: UIEdgeInsets {
            super.bottomContainerEdgeInset.with {
                $0.bottom += Screen.safeAreaB
            }
        }
        
        /// 创建从屏幕底部移入的操作面板初始布局。
        internal override func setup() {
            super.setup()
            
            backgroundColor = .clear
            
            contentView.snp.makeConstraints { make in
                make.top.equalTo(self.snp.bottom)
                make.leading.trailing.equalTo(0)
            }
        }
        
        /// 面板显示动画时长。
        var presentAnimationInterval: TimeInterval {
            0.25
        }
        /// 面板关闭动画时长。
        var dismissAnimationoInterval: TimeInterval {
            0.25
        }
        /// 根据显示状态重建约束并执行底部滑入或滑出动画。
        override func doAnimation(_ show: Bool,
                                  completion: @escaping () -> Void) {
            if show { layoutIfNeeded() }
            contentView.snp.remakeConstraints { make in
                make.leading.trailing.equalToSuperview()
                if show {
                    make.bottom.equalToSuperview()
                } else {
                    make.top.equalTo(self.snp.bottom)
                }
            }
            
            let interval = show ? presentAnimationInterval : dismissAnimationoInterval
            UIView.animate(withDuration: interval) {
                self.layoutIfNeeded()
                self.backgroundColor = show ? UIColor(gray: 0, alpha: 0.4) : .clear
            } completion: { _ in
                completion()
            }
        }
    }
    
    enum Sheet { }
}
 
