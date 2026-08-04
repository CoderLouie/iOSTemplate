# AGENTS.md

## 规则
1. 方法和属性要加中文注释


## UIKit 界面开发

新增、修改或审查 UIKit 页面与组件前，必须先阅读并遵循 [UIKit 界面编写规范](<docs/UIKit 界面编写规范.md>)。基类选择、生命周期、视图创建、组件边界、Auto Layout、Stack 使用、尺寸适配、图层布局和 UI 验证规则统一以该文档为准，`AGENTS.md` 不重复维护细则。

## 依赖（CocoaPods）

`platform :ios, '15.0'`，`use_frameworks!`，`inhibit_all_warnings!`。Pod 固定在 fork 分支：

- **SwifterKnife**（`develop` 分支）— 本项目的基础库。提供 `App`、`Screen`、`Console`、`Language`/`LocalizedKeyRepresentable`、`Then`（`.then`/`.do`/`.with`）、`SwiftyAdaptable`（`.fit` 屏幕适配）、`Reusable` 的 cell 注册，以及大量 UIKit/Foundation 扩展。
- **SnapKit** — Auto Layout DSL（`.snp.makeConstraints`）

## SwifterKnife 索引
1. `SwifterKnife` 的能力、适用场景和查阅顺序见 [SwifterKnife 知识库](<docs/SwifterKnife 知识库.md>)。
2. 遇到链式初始化、`<=>`、`.fit`、`GradientLabel`、`NormalStackView`、类型安全复用、日志、多语言、`UIView` 扩展、网格布局等场景，先查该文档与 SwifterKnife 源码。

