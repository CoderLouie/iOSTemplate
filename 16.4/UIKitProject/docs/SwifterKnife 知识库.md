# SwifterKnife 知识库

## 文档定位

`SwifterKnife` 是一套偏 UIKit、偏手工搭建 UI、偏 App 工程化的基础能力集合。它既包含语法糖，也包含尺寸适配、日志、多语言、列表复用、布局容器这类高频基础设施。

这份文档是通用版本，目标不是绑定某个具体项目，而是用于任何接入 `SwifterKnife` 的 iOS 工程，帮助快速判断：

1. 这个能力库里已经有什么。
2. 遇到什么场景应该优先复用它。
3. 每类能力更适合怎么用，才不会用偏。

## 查阅方式与边界

按当前需求从索引定位相关章节，无需全文阅读。已有明确用法时直接复用；API 签名或行为不明确时，再查项目当前依赖版本的对应源码。本文提供能力查询和通用建议；Mavixo 的 UIKit 编写规则以 [UIKit 界面编写规范](<UIKit 界面编写规范.md>) 为准，不要求统一改写已有代码或修改基础库。

## 场景化查阅索引

| 当前需求 | 相关能力与章节 |
|---|---|
| 创建视图、集中配置属性 | [链式初始化与简化语法](#1-链式初始化与简化语法)：`Then`、`ArrayBuilder`、`<=>`、`&&->` |
| 尺寸适配、安全区、导航栏高度 | [屏幕与尺寸适配](#2-屏幕与尺寸适配)：`Screen`、`SwiftyAdaptable`、`UIFont.fit` |
| Stack、双元素组合、渐变文字 | [UIKit 视图组织](#3-uikit-视图组织)：`NormalStackView`、`PairView`、`GradientLabel` |
| table / collection 注册与出队 | [列表复用](#4-列表复用)：`Reusable` 与类型安全 API |
| 版本号、包信息、Scheme、打开外链 | [App 运行时信息](#5-app-运行时信息)：`App` |
| 日志与耗时测量 | [日志与调试](#6-日志与调试)：`Console` |
| 语言切换与 RTL | [多语言](#7-多语言)：`Language`、`Lan` |
| 视图截图、首响应者、子视图管理 | [UIKit 视图辅助扩展](#8-uikit-视图辅助扩展)：`UIView+Add` |
| 轻量网格与布局容器 | [布局型容器](#9-布局型容器)：`VirtualView`、`SudokuView` |
| 查找其他现成扩展 | [Extension 总索引](#extension-总索引)：Dispatch、Foundation、Swift 标准库、QuartzCore / CoreGraphics、UIKit |

## 1. 链式初始化与简化语法

源码位置：
- `SwifterKnife/Classes/Base/Then.swift`
- `SwifterKnife/Classes/Utility/Funcs.swift`

### 能力说明

- `then`
  用于引用类型初始化后立即配置，返回对象本身。
- `do`
  用于对已有对象执行一段集中配置或副作用代码。
- `with`
  用于值类型拷贝后修改并返回新值。
- `assign`
  用于原地改写值类型。
- `ArrayBuilder`
  用于 builder 风格的数组构建，常见于 `UIStackView.horizontal {}` 这类 API。
- `<=>`
  用于“属性赋值 + 继续表达式返回值”的场景。
- `&&->`
  用于“条件成立才继续执行”的简写。
- `resultOf`
  用于把一段临时计算包装成表达式。
- `buildResult`
  用于从分支中直接构建一个结果值。

### 适用场景

- 在项目规定的视图搭建入口中创建视图。
- 想把“创建对象 + 配置属性”收拢到同一个表达式里。
- 需要一边给属性赋值，一边把视图继续传给 `stackView`、builder 或局部流程。
- 想避免一堆临时变量和重复命名，让 UI 代码更贴近视图层级。

### 使用建议

- 引用类型优先用 `then`，值类型优先用 `with`。
- `<=>` 适合“我要持有这个对象，但还想继续把它放进表达式里”的场景。
- `then`、`do` 只用于收拢相关配置，不要为了链式而额外套无意义层级。
- 如果一个局部视图只用一次，优先 `let xxx = UIView().then {}`，不要先升成属性再赋值。

## 2. 屏幕与尺寸适配

源码位置：
- `SwifterKnife/Classes/ScreenUtils/Screen.swift`
- `SwifterKnife/Classes/ScreenUtils/SwiftyAdaptable.swift`

### 能力说明

- `Screen.width` / `height` / `size` / `bounds`
  当前主屏幕尺寸信息。
- `Screen.safeAreaT` / `safeAreaB`
  当前方向下的安全区顶部和底部值。
- `Screen.navbarH` / `tabbarH`
  含安全区的导航栏和底栏高度。
- `Screen.bodyH` / `withoutHeaderH`
  内容区可用高度。
- `Screen.currentWindow` / `frontViewController` / `firstResponder`
  当前窗口、最前层控制器、首响应者查询能力。
- `.fit`
  按设计稿宽度做像素对齐适配。
- `.fitH`
  按设计稿高度适配。
- `.fitT`
  按去掉顶部安全区后的高度适配。
- `.fitC`
  按去掉顶部和底部安全区后的内容高度适配。
- `.fitS`
  小屏优先兜底的适配策略。
- `pix` / `pixFloor` / `pixCeil`
  像素对齐工具，避免半像素。
- `UIFont.fit`
  让字体也走统一适配。

### 适用场景

- 设计稿是固定基准尺寸，需要在不同设备上做统一缩放。
- 页面布局依赖导航栏、安全区、底栏、内容区高度。
- 需要控制 1px 边线、卡片尺寸、圆角、间距的像素对齐。
- 需要从全局拿当前窗口或当前前台控制器。

### 使用建议

- Mavixo 中项目常量、`.fit`、系统 Layout Guide 与 `Screen` 的选择，遵循 [UIKit 界面编写规范第 7 节](<UIKit 界面编写规范.md#7-屏幕适配与设计数值>)。
- 画细边框、分隔线、网格时优先用 `pixFloor` / `pixCeil` 修正边界。
- 适配基准要在项目层统一，不要多个页面各自定义一套设计参考值。

## 3. UIKit 视图组织

源码位置：
- `SwifterKnife/Classes/Extension/UIKit/UIStackView+Add.swift`
- `SwifterKnife/Classes/Views/GradientView.swift`

### 能力说明

- `NormalStackView`
  可像普通 `UIView` 一样承载背景色、圆角、边框的 `UIStackView` 变体。
- `UIStackView.horizontal` / `vertical`
  用 builder 风格快速创建横向或纵向 stack。
- `UIStackView.create(...)`
  统一指定 `axis`、`spacing`、`alignment`、`distribution`。
- `margin(_:)` / `spacing(_:)` / `alignment(_:)` / `distribution(_:)`
  常用 stack 参数的链式配置。
- `addArrangedSubviews(_:)`
- `prependArrangedSubview(_:)`
- `customSpacing(_:, at:)`
- `swap(_:_:)` / `swapAnimated(_:_:)`
- `PairView`
  两个视图组合成的轻量容器，派生出 `ImageLabel`、`LabelImage`、`Labels` 等常用别名。
- `GradientLabel`
  支持背景渐变与文字渐变，通过 `gradientComponent` 切换语义，并提供 `gradientColors`、`textInsets`、`textPosition` 和 UILabel 动态成员配置。

### 适用场景

- 需要快速搭建一排指标、一列表单、一组按钮或卡片内容区。
- 想直接给 stack 加背景色、圆角、描边，而不想再额外套一层容器。
- 组件内部是稳定的“双元素结构”，例如图标 + 文案、标题 + 值。
- 需要少量动态插入、交换 arranged subviews。
- 需要渐变文字或带渐变背景的文本，并希望保留基于真实文字与内边距的 `intrinsicContentSize`。

### 使用建议

- 确定使用 Stack 且需要背景、圆角等样式时，优先考虑 `NormalStackView`。
- Stack 与直接约束的选择，遵循 [UIKit 界面编写规范第 6 节](<UIKit 界面编写规范.md#6-uistackview-的使用边界>)。
- 按内容比例分配时，先试 `distribution = .fillProportionally`，不要先锁死子项宽度。
- `PairView` 适合结构极稳定的双元素视图；如果业务语义已经明显超出“双元素组合”，就应该写专门组件。
- 渐变文字优先使用 `GradientLabel` 并设置 `gradientComponent = .text`；不需要额外留白时将 `textInsets` 设为 `.zero`，不要在业务代码中重复实现 UILabel mask 和渐变图层布局。

## 4. 列表复用

源码位置：
- `SwifterKnife/Classes/Extension/UIKit/Reusable/Reusable.swift`
- `SwifterKnife/Classes/Extension/UIKit/Reusable/UITableView+Reusable.swift`
- `SwifterKnife/Classes/Extension/UIKit/Reusable/UICollectionView+Reusable.swift`

### 能力说明

- `Reusable`
  默认把类名作为 `reuseIdentifier`。
- `UITableView.register(cellType:)`
- `UITableView.dequeueReusableCell(for:cellType:)`
- `UITableView.register(headerFooterViewType:)`
- `UITableView.dequeueReusableHeaderFooterView(viewType:)`
- `UICollectionView.register(cellType:)`
- `UICollectionView.dequeueReusableCell(for:cellType:)`
- `UICollectionView.register(supplementaryViewType:ofKind:)`
- `UICollectionView.dequeueReusableSupplementaryView(ofKind:for:viewType:)`

### 适用场景

- 使用 `UITableView` 或 `UICollectionView` 的所有常规注册和出队流程。
- 想避免硬编码字符串 `reuseIdentifier`。
- 想让 cell、header、footer、supplementary view 的注册和出队保持统一模式。

### 使用建议

- 默认走类型安全 API，不要混用手写字符串和泛型注册。
- 基础 cell、header/footer 基类可以直接遵循 `Reusable`，减少样板代码。
- 如果一个项目准备统一列表风格，最好把这套注册出队方式作为基础约定固定下来。

## 5. App 运行时信息

源码位置：
- `SwifterKnife/Classes/Tiger/App.swift`

### 能力说明

- `App.nowTimes` / `App.nowTimems`
  秒级、毫秒级时间戳。
- `App.delegate` / `App.window`
  `UIApplicationDelegate` 与主窗口入口。
- `App.isDebug` / `App.isInTestFlight`
  调试态与 TestFlight 判断。
- `App.schemes` / `mainScheme`
  URL Scheme 读取。
- `App.version` / `build` / `bundleId`
  App 基本包信息。
- `App.displayName` / `appName` / `desktopName`
  应用展示名读取。
- `App.gotoSetting()`
  跳系统设置。
- `App.openURL(_:)` / `openURLString(_:)`
  统一处理外链打开。

### 适用场景

- 需要读取版本号、构建号、包名、应用名。
- 需要根据 `Debug`、`TestFlight`、Scheme 做环境判断。
- 需要统一跳设置页或打开外部链接。
- 需要读当前 app 的 delegate 或主窗口。

### 使用建议

- 读 App 元信息优先从 `App` 走，不要在业务层重复拆 `Bundle`。
- 外链打开、跳设置这类通用动作统一收口，避免项目里散落多个实现。
- 依赖窗口或 delegate 的代码尽量集中在基础层或协调层，减少业务层耦合。

## 6. 日志与调试

源码位置：
- `SwifterKnife/Classes/Utility/Console.swift`

### 能力说明

- `Console.log`
  普通调试日志。
- `Console.log(whose:)`
  自动带调用对象类型信息。
- `Console.logFunc(whose:)`
  快速打印函数进入点。
- `Console.trace`
  更适合重要链路追踪的日志。
- `Console.osInfo` / `osDebug` / `osError` / `osFault`
  基于 `OSLog` 的系统日志输出。
- `Console.measure`
  测量一段同步代码耗时。
- `Console.Tag`
  统一标签体系。

### 适用场景

- 生命周期观察、状态切换、关键流程调试。
- 需要统一日志格式，方便搜索和筛查。
- 想快速测量某段代码的耗时。
- 需要区分普通日志、错误日志、链路日志。

### 使用建议

- 当前排障或观测需要时，在相关基础设施、页面生命周期或异步回调入口接入 `Console`，不批量补充无关日志。
- 日志尽量保留业务语义，不要只打印“到了这里”。
- 需要后续长期排障的链路，优先带 `tag` 或 `whose`，避免日志不可检索。
- `measure` 适合轻量同步测量；更复杂的性能分析仍应使用专业工具。

## 7. 多语言

源码位置：
- `SwifterKnife/Classes/Utility/Localize/Language.swift`

### 能力说明

- `Language`
  语言值对象，封装语言 code、展示名、方向等信息。
- `Language.displayName`
  可读语言名。
- `Language.direction`
  可直接判断 LTR / RTL。
- `Language.preferredFirst`
  设备首选语言。
- `Lan.main`
  主 bundle 的语言管理器。
- `Lan.current`
  当前语言，带缓存与持久化。
- `Lan.didChangeNotification`
  语言切换通知。
- `Lan.available()`
  当前 bundle 支持的语言集合。
- `Lan.bestMatch(for:)`
  根据设备或指定 code 选择最佳匹配语言。

### 适用场景

- App 内支持手动切换语言。
- 需要统一管理语言缓存、当前语言、语言切换广播。
- 需要处理 RTL 布局或根据语言方向调整 UI。
- 需要读取当前 bundle 的可用语言列表。

### 使用建议

- 语言切换统一围绕 `Lan` 做，不要让页面自己去写 `UserDefaults`。
- 需要关心布局方向时，优先读 `Language.direction`，不要自己维护语言白名单。
- 如果项目有自己的语言枚举，可以在业务层包一层，但底层状态管理仍建议复用 `Lan`。

## 8. UIKit 视图辅助扩展

源码位置：
- `SwifterKnife/Classes/Extension/UIKit/UIView+Add.swift`

### 能力说明

- `screenshot` / `pngScreenshot` / `imageOfDrawHierarchy(_:)`
  视图截图能力。
- `parentViewController`
  从视图反查所在控制器。
- `firstResponder()`
  在视图树中查找首响应者。
- `removeSubviews()`
  清空所有子视图。
- `removeGestureRecognizers()`
  清空所有手势。
- `enqueueSubview(_:config:)`
  一边添加子视图，一边就地配置。
- 动画快捷方法：
  `fadeIn`、`fadeOut`、`rotate`、`scale`、`shake`

### 适用场景

- 动态重建一个容器的子视图内容。
- 调试或导出某个视图的截图。
- 需要从视图层反查父控制器。
- 需要快速补一个简单动画或状态反馈。

### 使用建议

- 清空容器内容优先 `removeSubviews()`，避免手写遍历。
- `enqueueSubview` 适合中小型视图搭建；复杂组件仍建议直接按层级显式写布局。
- 动画快捷方法适合轻量反馈，不要拿来替代完整交互动画设计。

## 9. 布局型容器

源码位置：
- `SwifterKnife/Classes/Views/LayoutView.swift`

### 能力说明

- `VirtualView`
  只参与布局、不承担常规渲染职责的轻量容器。
- `SudokuView`
  网格型布局容器，支持列宽比例、行高比例、边距、自动算自身高度、瀑布流、固定列数排布等策略。

### 适用场景

- 需要一个比 `UIStackView` 更自由、但又不想立刻上 `UICollectionView` 的规则布局容器。
- 需要按列比例、行比例或瀑布流思路布局一组普通 `UIView`。
- 需要一个不强调渲染、只负责承载布局的中间层。

### 使用建议

- 数据量不大、布局规则明确时，`SudokuView` 很适合作为轻量替代方案。
- 如果列表项很多、复用和性能要求高，仍应优先考虑 `UICollectionView`。
- `VirtualView` 适合布局语义容器，不适合承载复杂视觉效果或交互状态。

## Extension 总索引

`SwifterKnife/Classes/Extension` 下面并不只有 `UIView+Add`，而是按命名空间拆成了几大类扩展。前面几个章节讲的是高频能力，这里补完整索引，方便在别的项目里按需检索。

### 1. Dispatch

文件：
- `DispatchQueue+Add.swift`

能力点：
- 判断当前是否主线程、当前队列标签
- 判断是否在指定队列
- `after` / `afterItem`
- `once` / `deonce`

适用场景：
- 延迟执行一段 UI 或业务逻辑
- 防止某段初始化逻辑重复执行
- 调试线程归属和当前队列

使用建议：
- 需要按标识去重执行一次性逻辑时，可使用 `DispatchQueue.once`；普通初始化无需额外引入去重机制。
- 需要可取消延迟任务时，用 `afterItem`

### 2. Foundation

文件：
- `Data+Add.swift`
- `Date+Add.swift`
- `NSObject+Add.swift`
- `URL+Add.swift`
- `UUID+Add.swift`

能力点：
- `Data`
  bytes、字符串转换、JSON 反序列化
- `Date`
  年月日时分秒、周、季度等日历组件访问
- `NSObject`
  关联对象、弱关联对象、轻量对象口袋 `pocket`、同步锁封装
- `URL`
  query 参数读取与拼接、路径裁剪、去 scheme
- `UUID`
  UUID 转字节数组

适用场景：
- 解析原始数据、调试字节内容
- 处理时间组件而不想重复写 `Calendar`
- 给对象动态挂状态或缓存
- 拼接 URL 参数、读取回调链接参数

使用建议：
- 无法直接增加存储属性且确需给现有对象补轻量状态时，可考虑 `AssociationKey` 和关联对象工具。
- URL 参数拼装优先统一走 `URL+Add`，避免字符串拼接出错
- 时间拆分场景适合 `Date+Add`，更复杂的格式化仍建议专门封装 formatter

### 3. Swift 标准库

文件：
- `Array+Add.swift`
- `BidirectionalCollection+Add.swift`
- `Bool+Add.swift`
- `Collection+Add.swift`
- `Comparable+Add.swift`
- `Dictionary+Add.swift`
- `FloatingPoint+Add.swift`
- `Int+Add.swift`
- `KeyPath+Add.swift`
- `MutableCollection+Add.swift`
- `Optional+Add.swift`
- `Range+Add.swift`
- `RangeReplaceableCollection+Add.swift`
- `Result+Add.swift`
- `Sequence+Add.swift`
- `SignedInteger+Add.swift`
- `String+Add.swift`

能力点：
- 集合类
  安全下标、去重、分组、排序、切片、统计频次、按 keyPath 排序或筛选
- `Dictionary`
  批量增删 key、key/value 映射、按 key 取子集、对象字典懒构建
- `Optional`
  赋默认值、类型映射、过滤、`zip`、`isNilOrEmpty`
- `Result`
  success/failure 快速访问、`tryMap`、统一 unwrap
- `Comparable` / `FloatingPoint` / `Int` / `SignedInteger`
  clamp、近似比较、角度换算、奇偶/正负判断、时间文案
- `KeyPath`
  基于 keyPath 生成谓词和排序器
- `String`
  base64、校验、trim、emoji/字母/数字判断等

适用场景：
- 业务层大量做数组、字典、可选值清洗和转换
- 想把排序、筛选、去重写得更声明式
- 想减少零散工具函数，把通用数据处理贴回标准库类型

使用建议：
- 这些扩展很丰富，但不要为了“炫技”滥用自定义运算符；优先用于能显著提高清晰度的场景
- 基于 keyPath 的排序和筛选很适合列表数据整理
- `Optional` 和集合扩展很适合收敛常见判空、去重、拆分逻辑

### 4. QuartzCore / CoreGraphics

文件：
- `CAAnimation+Add.swift`
- `CALayer+Add.swift`
- `CATransform3D+Add.swift`
- `CGAffineTransform+Add.swift`
- `CGPoint+Add.swift`
- `CGRect+Add.swift`
- `CGSize+Add.swift`

能力点：
- `CAAnimation`
  动画开始/结束闭包、预设弹跳/旋转动画、事务动画封装
- `CALayer`
  暂停/恢复动画、移除子 layer、渐变色便捷访问
- `CATransform3D` / `CGAffineTransform`
  平移、缩放、旋转、拼接、求逆、2D/3D 转换
- `CGPoint` / `CGRect` / `CGSize`
  距离、中心点、角点、aspectFit / aspectFill、四则运算、近似比较

适用场景：
- 自定义动画、转场、轻量图形变换
- 手工布局时做几何计算
- 图片裁切、缩放、容器适配

使用建议：
- 复杂动画优先把通用片段收敛到这里，不要散落魔法数
- 纯几何运算优先复用这些扩展，避免页面层重复写坐标和尺寸推导

### 5. UIKit

文件：
- `UIBarButtonItem+Add.swift`
- `UIButton+Add.swift`
- `UICollectionView+Add.swift`
- `UIColor+Add.swift`
- `UIEdgeInset+Add.swift`
- `UIFont+Add.swift`
- `UIImage+Add.swift`
- `UINavigationBar+Add.swift`
- `UINavigationController+Add.swift`
- `UIScrollView+Add.swift`
- `UIStackView+Add.swift`
- `UITableView+Add.swift`
- `UIView+Add.swift`
- `UIViewController+Add.swift`
- `Reusable/*`

能力点：
- `UIBarButtonItem`
  flexible / fixed space、快速加 target
- `UIButton`
  闭包事件、点击位置判断、图片标题排版、常用状态属性快捷访问
- `UICollectionView` / `UITableView`
  常用配置、可见 cell 查询、定位首尾行、批量选择与刷新辅助
- `UIColor`
  hex/rgba 创建、颜色比较、分量读取
- `UIEdgeInsets`
  方向尺寸、加减法、局部 inset 调整
- `UIFont`
  常用 weight 快捷创建、动态注册字体
- `UIImage`
  压缩、裁切、缩放、旋转、平均色、模板图/原图切换
- `UINavigationBar` / `UINavigationController`
  透明导航栏、统一标题样式、条件 pop、过渡 push/pop
- `UIScrollView`
  上下左右滚动、截图、可见区域、contentInset/contentOffset 辅助值
- `UIStackView`
  快速创建、批量 arrangedSubviews、spacing / margin / distribution 链式配置
- `UIView`
  截图、找父控制器、清空子视图、动画、查首响应者
- `UIViewController`
  child VC 嵌入与移除、popover、share、alert、modal 判断
- `Reusable`
  table/collection 类型安全注册与出队

适用场景：
- 绝大多数 UIKit 业务开发场景
- 写页面搭建、媒体处理、滚动控制、导航控制、弹窗分享、列表复用

使用建议：
- 先查对应 UIKit 扩展，再决定要不要新写页面级工具方法
- 颜色、图片、滚动、导航这类高频碎片能力，尽量统一从扩展层复用
- 事件闭包类扩展虽然方便，但要注意生命周期与循环引用

## 使用原则

1. 先复用已有能力，再新增项目内工具层。
2. 先用贴近 UIKit 的轻量封装，再考虑更重的抽象。
3. 发现基础库缺口时可提出沉淀建议；仅在任务明确包含基础库变更时实施，不自动扩大修改范围。
