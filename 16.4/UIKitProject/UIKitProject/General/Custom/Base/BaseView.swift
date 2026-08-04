//
//  BaseView.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit
import SwifterKnife

class BaseView: UIView {

    /// 使用代码创建基础视图并触发统一配置入口。
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    /// 由子类重写以创建子视图、样式和约束。
    func setup() {
    }

    /// 禁止通过 Storyboard 或 XIB 解码创建业务视图。
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


class BaseControl: UIControl {
    /// 使用代码创建基础控件并触发统一配置入口。
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    /// 由子类重写以创建子视图、样式和约束。
    func setup() { }

    /// 控件当前的选择状态，变化时通知子类更新外观。
    override var isSelected: Bool {
        didSet {
            guard oldValue != isSelected else { return }
            updateWhenSelectStateDidChange(isSelected)
        }
    }

    /// 由子类重写以响应选择状态变化。
    func updateWhenSelectStateDidChange(_ selected: Bool) {}

    /// 控件当前的可用状态，变化时通知子类更新外观。
    override var isEnabled: Bool {
        didSet {
            guard oldValue != isEnabled else { return }
            updateWhenEnableStateDidChange(isEnabled)
        }
    }

    /// 由子类重写以响应可用状态变化。
    func updateWhenEnableStateDidChange(_ enabled: Bool) {}

    /// 禁止通过 Storyboard 或 XIB 解码创建业务控件。
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


class BaseTableCell: UITableViewCell, Reusable {
    /// 使用代码创建表格单元格并触发统一配置入口。
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    /// 由子类重写以创建单元格内容、样式和约束。
    func setup() {}

    /// 禁止通过 Storyboard 或 XIB 解码创建业务单元格。
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class BaseCollectionCell: UICollectionViewCell, Reusable {
    /// 使用代码创建集合单元格并触发统一配置入口。
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    /// 由子类重写以创建单元格内容、样式和约束。
    func setup() { }

    /// 禁止通过 Storyboard 或 XIB 解码创建业务单元格。
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


class BaseCollectReusableView: UICollectionReusableView, Reusable {
    /// 使用代码创建集合补充视图并触发统一配置入口。
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    /// 禁止通过 Storyboard 或 XIB 解码创建业务补充视图。
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 由子类重写以创建补充视图内容、样式和约束。
    func setup() {}
}

class BaseTableReusabelView: UITableViewHeaderFooterView, Reusable {
    /// 使用代码创建表格头尾视图并触发统一配置入口。
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setup()
    }

    /// 由子类重写以创建头尾视图内容、样式和约束。
    func setup() {}

    /// 禁止通过 Storyboard 或 XIB 解码创建业务头尾视图。
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
