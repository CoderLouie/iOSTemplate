# SwifterKnife 知识库

## 文档定位

`SwifterKnife` 是一套偏 UIKit、偏手工搭建 UI、偏 App 工程化的基础能力集合。它既包含语法糖，也包含尺寸适配、日志、多语言、列表复用、布局容器这类高频基础设施。

这份文档是通用版本，目标不是绑定某个具体项目，而是用于任何接入 `SwifterKnife` 的 iOS 工程，帮助快速判断：

1. 这个能力库里已经有什么。
2. 遇到什么场景应该优先复用它。
3. 每类能力更适合怎么用，才不会用偏。

## 模块总览

`SwifterKnife` 的能力可以分成 16 类：

1. 链式初始化与简化语法：`Then`、`ArrayBuilder`、`<=>`、`&&->`
2. 屏幕与尺寸适配：`Screen`、`SwiftyAdaptable`、`UIFont.fit`
3. UIKit 视图组织：`NormalStackView`、`UIStackView` 扩展、`PairView`、`ToupleView`、`NewButton`
4. 列表复用：`Reusable`、`UITableView/UICollectionView` 类型安全注册与出队
5. App 运行时信息：`App`
6. 日志与调试：`Console`
7. 多语言：`Language`、`Lan`、`LocalizedKeyRepresentable`
8. Extension 体系：`Dispatch`、`Foundation`、`SwiftStdlib`、`QuartzCore`、`UIKit`
9. 布局型容器：`VirtualView`、`SudokuView`
10. 滚动、流式与分隔布局：`ScrollStackView`、`LinearFlowView`、`SeparatorView`
11. 文本、按钮与输入组件：`PaddingLabel`、`PaddingButton`、`TextField`、`Input`、`PlaceholderTextView`、`GrowingTextView`
12. 图片、渐变、形状与交互组件：`AspectFitView`、`FitVImageView`、`GradientControl`、`RoundedView`、`RatingControl`
13. 轮播与分页：`CarouselView`、`ATPageView`
14. 异步、计时与调用频控：`Promise`、`Promises`、`TimedLimiter`、`DebouncedLimiter`、`Timer` 扩展
15. 通用工具与数据设施：富文本、正则、随机数、触感、键盘、属性包装器、基础数据结构、弱引用集合、`JSON`、`SandBox`
16. 屏幕调试与浮层：`SKS`、`ScreenLogLevel`、`PopContainer`、轻量约束构造器

## 扫描基线与覆盖边界

本文以当前工程 `Podfile.lock` 锁定的 `SwifterKnife 0.3.0`、`develop` 分支提交 `c6573dadea768f5cedaa29a0d7cef6f8944c00cd` 为准，扫描范围是 `SwifterKnife/Classes/**/*.swift`，共 90 个 Swift 文件（47 个 Extension 文件、43 个其他源码文件）。

- `Extension` 目录的全部文件在“Extension 总索引”中逐文件列出。
- 其余目录的全部文件在各编号章节的“源码位置”中列出；只有内部实现的文件也会注明其归属。
- “能力说明”覆盖可从业务工程使用的公开类型和主要入口，不把源码注释块中的示例声明当成有效 API。例如 `Then.swift` 中被整段注释的 `Chain`、`UIView+Add.swift` 中被注释的 `XConfiguration` 不属于当前可用能力。
- 下划线开头或未公开的控制器、window、cell 等只作为公开能力的内部实现记录，不建议业务代码直接依赖。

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
- 一次性初始化逻辑优先 `DispatchQueue.once`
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
  `AssociationKey` / `AssociationPolicy` / `Associable` 关联对象、弱关联对象、轻量对象口袋 `pocket`、同步锁封装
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
- 需要给现有对象补轻量状态时，优先考虑 `AssociationKey` 和关联对象工具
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
  `TargetAction` 闭包事件、`TouchPosition` 点击象限判断、图片标题排版、常用状态属性快捷访问
  `ToupleView`（及 `ATImageLabel` / `ATLabelImage` / `ATDupleView` / `ATLabels`）以 frame 布局两个元素；`NewButton` 支持图片在标题四周排列；`SelectableManager` 管理一组控件的单选/可取消选择状态
- `UICollectionView` / `UITableView`
  常用配置、可见 cell 查询、定位首尾行、批量选择与刷新辅助
- `UIColor`
  hex/rgba 创建、颜色比较、分量读取
- `UIEdgeInsets`
  方向尺寸、加减法、局部 inset 调整
  `SFEdgeInsets` 是兼容用类型别名，等同于 `UIEdgeInsets`
- `UIFont`
  常用 weight 快捷创建、动态注册字体
- `UIImage`
  压缩、裁切、缩放、旋转、平均色、模板图/原图切换
- `UINavigationBar` / `UINavigationController`
  透明导航栏、统一标题样式、条件 pop、过渡 push/pop
- `UIScrollView`
  上下左右滚动、截图、可见区域、contentInset/contentOffset 辅助值，以及 `BatchUpdatable` 批量更新协议
- `UIStackView`
  快速创建、批量 arrangedSubviews、spacing / margin / distribution 链式配置
- `UIView`
  截图、找父控制器、清空子视图、动画、查首响应者，以及视图命中测试模式匹配运算符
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
- `ToupleView` / `NewButton` 是 frame + `intrinsicContentSize` 方案；新页面如果只需同轴排列且 Auto Layout 语义更清楚，优先考虑 `PairView` / `UIStackView`
- `SelectableManager` 适合单选控件组；复杂选择规则、跨分组状态或可复用列表选择仍由业务状态模型管理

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
- `ResultBuilder<T>`
  `buildResult` 背后的 result builder；`OptionalType` / `OptionalInitType` 为 Optional 与弱引用容器提供统一抽象，`Provider<T>` 是无参值提供闭包别名。

### 适用场景

- 页面或组件在 `setup()` 里批量创建视图。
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
- `UIDesignReference` / `UIDesigner` / `ScreenAdaptor`
  默认以 iPhone 15 为设计参考，也可通过 `value.ui(ref:)` 临时选择 iPhone X、iPhone 12 或自定义参考尺寸；`PixelAligment` 控制映射后的像素取整策略。
- `SwiftyAdaptable`
  不只支持数值，也支持 `CGPoint`、`CGSize`、`CGRect`、`UIEdgeInsets` 整体适配，并提供 `.fitA`、`.even`、`.sfloor`、`.sceil` 等补充策略。
- 适配配套协议
  `CGFloatConvertable` 把常见数值统一转为 CGFloat；`BaseDesignable` / `UIDesignable` 描述宽、高、去顶部与内容区适配器，通常由 `UIDesigner` 间接使用，业务类型一般不必自行实现。

### 适用场景

- 设计稿是固定基准尺寸，需要在不同设备上做统一缩放。
- 页面布局依赖导航栏、安全区、底栏、内容区高度。
- 需要控制 1px 边线、卡片尺寸、圆角、间距的像素对齐。
- 需要从全局拿当前窗口或当前前台控制器。

### 使用建议

- 规则型尺寸优先走 `.fit`，不要裸写一堆经验数。
- 跟安全区、导航栏、底栏有关系的布局，优先从 `Screen` 取值，不要自己推导。
- 画细边框、分隔线、网格时优先用 `pixFloor` / `pixCeil` 修正边界。
- 适配基准要在项目层统一，不要多个页面各自定义一套设计参考值。
- 只有明确需要另一套设计基准时才用 `ui(ref:)`；常规页面统一依赖 `UIDesignReference.stander`，避免同一页面混用多个参考系。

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
- `ViewsBuilder`
  是 `ArrayBuilder<UIView>` 的别名，供 stack 与 scroll-stack builder 统一接收单个视图、视图数组、可选视图、分支和循环结果。

### 适用场景

- 需要快速搭建一排指标、一列表单、一组按钮或卡片内容区。
- 想直接给 stack 加背景色、圆角、描边，而不想再额外套一层容器。
- 组件内部是稳定的“双元素结构”，例如图标 + 文案、标题 + 值。
- 需要少量动态插入、交换 arranged subviews。
- 需要渐变文字或带渐变背景的文本，并希望保留基于真实文字与内边距的 `intrinsicContentSize`。

### 使用建议

- 需要视觉样式的 stack 优先用 `NormalStackView`，不要退回普通 `UIView` 手动排子视图。
- 同构内容优先先想 `UIStackView`，不要一开始就手写 frame 或过度封装。
- 按内容比例分配时，先试 `distribution = .fillProportionally`，不要先锁死子项宽度。
- `PairView` 适合结构极稳定的双元素视图；如果业务语义已经明显超出“双元素组合”，就应该写专门组件。
- `DupleView`、`ImageLabel`、`LabelImage`、`Labels` 是 `PairView` 的常用类型别名，优先按元素顺序选择语义匹配的别名。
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

- 基础设施、页面生命周期、异步回调入口都适合接入 `Console`。
- 日志尽量保留业务语义，不要只打印“到了这里”。
- 需要后续长期排障的链路，优先带 `tag` 或 `whose`，避免日志不可检索。
- `measure` 适合轻量同步测量；更复杂的性能分析仍应使用专业工具。

## 7. 多语言

源码位置：
- `SwifterKnife/Classes/Utility/Localize/Language.swift`
- `SwifterKnife/Classes/Utility/Localize/LocalizedKeyRepresentable.swift`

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
- `LocalizedKeyRepresentable`
  让 `String` 或 `String` raw-value 枚举统一提供 `key`、`table` 和本地化结果，支持系统当前语言、指定 App 语言和参数格式化。
- `LocalizedKey`
  同时封装 key 与 tableName，适合 key 分散在多个 `.strings` 表的场景。

### 适用场景

- App 内支持手动切换语言。
- 需要统一管理语言缓存、当前语言、语言切换广播。
- 需要处理 RTL 布局或根据语言方向调整 UI。
- 需要读取当前 bundle 的可用语言列表。

### 使用建议

- 语言切换统一围绕 `Lan` 做，不要让页面自己去写 `UserDefaults`。
- 需要关心布局方向时，优先读 `Language.direction`，不要自己维护语言白名单。
- 如果项目有自己的语言枚举，可以在业务层包一层，但底层状态管理仍建议复用 `Lan`。
- 业务文案 key 建议用遵循 `LocalizedKeyRepresentable` 的枚举收口；需要动态 key 时可直接使用 `String`，需要固定表名时使用 `LocalizedKey`。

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
- `SudokuView.LayoutBehavior`
  `.autoSelfHeight` 按子视图高度推导容器高度，可选行内 top/center/bottom、固定列流或瀑布流；`.autoCellSize` 在容器宽高已知时按列宽/行高比例分配 cell。
- `SudokuView.Alignment`
  `.inline(.top/.center/.bottom)` 按行对齐，`.fixedMargin` 固定分配到各列，`.waterflow` 每次放入当前最短列。
- `SudokuView.Position` / `CellHeightClosure`
  在自定义高度闭包中提供当前 row、column 和已计算的 cell 宽度。

### 适用场景

- 需要一个比 `UIStackView` 更自由、但又不想立刻上 `UICollectionView` 的规则布局容器。
- 需要按列比例、行比例或瀑布流思路布局一组普通 `UIView`。
- 需要一个不强调渲染、只负责承载布局的中间层。

### 使用建议

- 数据量不大、布局规则明确时，`SudokuView` 很适合作为轻量替代方案。
- 如果列表项很多、复用和性能要求高，仍应优先考虑 `UICollectionView`。
- `VirtualView` 适合布局语义容器，不适合承载复杂视觉效果或交互状态。

## 10. 滚动、流式与分隔布局

源码位置：
- `SwifterKnife/Classes/Views/StackView/ScrollStackView.swift`
- `SwifterKnife/Classes/Views/StackView/SeparatorView.swift`
- `SwifterKnife/Classes/Views/LinearFlowView.swift`

### 能力说明

- `ScrollStackView`
  在 `UIScrollView` 内封装一个公开只读的 `container: UIStackView`，自动切换横/纵轴的交叉方向等尺寸约束。可用 `.vertical`、`.horizontal`、`.normalized`，或 `hScrollStack {}` / `vScrollStack {}` builder 创建。
- `ScrollStackView.axis` / `axis(_:)`
  在纵向滚动时固定 stack 宽度，在横向滚动时固定 stack 高度，并同步切换 bounce 方向。
- `ScrollStackView.contentInset(_:)`
  设置滚动内容边距；`makeCompressed(_:)` 可按内容压缩自身主轴尺寸并在超过上限时启用滚动，`makeFill(_:)` 用于内容不足指定边长时补齐容器。
- `normalized: true`
  让内部容器使用 `NormalStackView`，从而直接承载背景、圆角或边框；否则使用普通 `UIStackView`。
- `LinearFlowView`
  以手工 frame 把子视图按固有尺寸从左到右换行，支持 `contentInset`、`marginX`、`marginY`、`minPlaceWidth` 和自定义 `cellSize`。
- `LinearFlowView.LayoutBehavior`
  `.fixedWidth` 按已知宽度自然换行；`.autoWidth(numberOfLines)` 反推指定行数下所需宽度；`.fixedWidth1(createView:onDidLayout:)` 可在布局过程中按闭包持续创建、忽略或停止添加子视图。
- `LinearFlowView.InlineAction`
  供动态创建布局回调返回 `.ignore`、`.goon` 或 `.exit`，分别表示跳过当前项、继续加入或结束创建。
- `LinearFlowView.linesCount` / `totalWidth` / `totalHeight`
  暴露最近一次布局结果，并通过 `intrinsicContentSize` 向 Auto Layout 提供内容尺寸。
- `SeparatorView`
  提供像素级横线或竖线，`axis` 决定方向，`thickness` 决定厚度，默认颜色为 `UIColor.systemSeparatorLine`。

### 适用场景

- 数量不大、同轴排列但整体可能溢出的表单、设置项、按钮组：使用 `ScrollStackView`。
- 标签、筛选项、关键词、徽章等宽度不一致且需要自动换行的内容：使用 `LinearFlowView`。
- Stack 或普通布局中需要不被交叉轴拉伸的单像素分隔线：使用 `SeparatorView`。

### 使用建议

- `ScrollStackView` 是“小规模 stack 内容 + 滚动”的容器；数据量大、需要 cell 复用或增量更新时仍使用 `UITableView` / `UICollectionView`。
- 使用 `ScrollStackView` 时直接配置 `container.spacing`、`alignment`、`distribution` 并添加 arranged subviews；不要把普通 subview 加到 scroll view 本体上。
- `contentInset` 与 `layoutMargins` 都会改写内部等尺寸约束，统一选一种边距入口，避免先后赋值产生难以判断的结果。
- 调用 `makeCompressed(_:)` 前先把视图加入父视图并确保内部内容约束完整；它依赖 `systemLayoutSizeFitting`，计算失败时会返回 `-1`。
- `makeCompressed(_:)` 结果中的首项为 `-1` 表示无法计算、`0` 表示内容未超上限、`1` 表示按上限启用滚动；第二项表示更新了已有主轴约束，还是新建了约束。
- `makeFill(_:)` 当前源码最终写入的是内部 container 宽度约束。只在这个行为符合目标布局时使用，横纵轴或动态尺寸场景必须实际验证。
- `LinearFlowView` 直接管理其全部 `subviews`，不要混入背景或装饰子视图；这类装饰应放在外层容器。
- `.fixedWidth` 必须先获得有效 `bounds.width`；Auto Layout 下应给出明确水平约束，再让内容高度通过 intrinsic size 或布局结果更新。
- `cellSize` 未返回有效尺寸时会依次回退到子视图 `intrinsicContentSize` 和 `frame.size`。自定义子项至少要有一个可靠尺寸来源。

## 11. 文本、按钮与输入组件

源码位置：
- `SwifterKnife/Classes/Views/PaddingLabel.swift`
- `SwifterKnife/Classes/Views/PaddingButton.swift`
- `SwifterKnife/Classes/Views/TextField.swift`
- `SwifterKnife/Classes/Views/CustomTextView.swift`
- `SwifterKnife/Classes/Views/Position.swift`

### 能力说明

- `PaddingLabel`
  通过 `textInsets` 扩展文字内边距，并用 `textPosition: Position` 在可用区域内按九宫格位置摆放文字；`intrinsicContentSize` 会包含内边距。
- `PaddingButton`
  通过 `containerInset` 在 UIButton 原有 intrinsic size 外追加点击/视觉留白，默认只增加左右各 10pt。
- `Position`
  是 `CGPoint` 的语义别名，提供 `.leftTop`、`.leftCenter`、`.center`、`.rightBottom` 等九宫格定位常量，也被 `GradientLabel` 使用。
- `TextField`
  通过 `insets` 统一调整文本、占位符、编辑区域，并在计算时为常驻/编辑态的 `rightView` 预留宽度。
- `Input`
  在 `TextField` 上增加 `maxLength`、`onTextDidChange`、`onMaxLength`、`onReturnKeyPressed`，并处理中文输入法 marked text，避免组合输入阶段误截断。
- `PlaceholderTextView`
  支持普通或富文本 placeholder、最大长度、结束编辑自动 trim，以及文本变化/达到长度上限/结束编辑闭包。
- `GrowingTextView`
  支持 placeholder、最大长度、`minHeight` / `maxHeight` 自动增高和 `GrowingTextViewDelegate.textViewDidChangeHeight` 回调；达到最大高度后改为内部滚动。

### 适用场景

- 标签、徽章、提示块需要可靠的文字内边距和 intrinsic size。
- 按钮只需要在系统内容尺寸外扩充留白，而不需要重写完整图片标题布局。
- 单行输入需要内边距、字数限制和回车动作。
- 多行输入需要 placeholder、字数限制，或输入框随内容在限定高度内增长。

### 使用建议

- 只需要文字内边距时用 `PaddingLabel`；需要渐变背景或渐变文字时用 `GradientLabel`；不要因为样式差异混淆两者职责。
- `PaddingLabel.textInsets` 和 `PaddingButton.containerInset` 最好在加入约束前确定。运行时修改并依赖 intrinsic size 变化时，调用 `invalidateIntrinsicContentSize()` 触发重新布局。
- `PaddingButton` 是尺寸扩边，不负责图片与标题相对位置；四向图片标题排列使用 `NewButton`，同轴简单组合也可用 `PairView`。
- `Input` 自己担任 `UITextFieldDelegate`。如果页面还需要更多 delegate 行为，优先通过公开闭包扩展或封装子类，避免直接替换 delegate 导致回车处理失效。
- `GrowingTextView` 通过等高约束控制增长；使用前给它明确宽度，并确认高度约束没有与外部另一套固定高度模型冲突。
- 所有最大长度组件都按 Swift `String.count` 截断；若产品按 UTF-16、字节或特定组合字符计数，需要业务层另行定义规则。

## 12. 图片、渐变、形状与交互组件

源码位置：
- `SwifterKnife/Classes/Views/AspectImageView.swift`
- `SwifterKnife/Classes/Views/GradientView.swift`
- `SwifterKnife/Classes/Views/Position.swift`
- `SwifterKnife/Classes/Views/RatingView.swift`

### 能力说明

- `AspectFitContainer`
  把 `contentView` 按 `ratioSize` 或其 intrinsic size 等比缩放进 `contentInset`，并支持 `imageContentModel` 九宫格对齐和 `didLayoutContentView` 回调。
- `AspectFitView`
  `AspectFitContainer` 的图片版本，公开 `image` 和只读 `imgView`。
- `FitVImageView` / `FitHImageView`
  分别在“宽度已知时按图片比例推导高度”和“高度已知时推导宽度”的场景提供 intrinsic size；`ratioMap` 可覆盖默认图片宽高比。
- `GradientControl`
  交互型渐变控件，可把渐变应用于背景或边框，并支持按指定方向/方式生成圆角。
- 渐变配套枚举
  `GradientLabel.GradientComponent` 区分背景/文字，`GradientControl.GradientComponent` 区分背景/边框；`RoundedDirection` 与 `RoundedWay` 描述圆角方向和计算方式。
- `ShapeView`
  以 `CAShapeLayer` 渲染外部提供的 `path` 和 `color`，适合轻量静态矢量形状。
- `RectCorner` / `RoundedLayer` / `RoundedView`
  支持四个角分别指定半径，`RoundedView` 会在 `layoutSubviews()` 中把 mask frame 更新到当前 bounds。
- `RatingControl`
  基于普通图与高亮图显示星级，支持 `grade`、`minGrade`、`weight`、`accuracy`、点击/拖动评分以及指示动画，并通过标准 `UIControl.Event` 发出编辑事件。

### 适用场景

- 图片需要在容器中等比缩放并靠边/居中，而容器本身尺寸由外部决定。
- 图片一个轴固定、另一个轴严格随资源比例变化。
- 需要渐变边框、方向性圆角、非对称圆角遮罩或简单 shape path。
- 星级评分、只读评分展示、允许整星或小数精度的拖动选择。

### 使用建议

- `FitVImageView` 必须先有可靠宽度，`FitHImageView` 必须先有可靠高度；如果两个轴都由父容器决定，使用普通 `UIImageView` 和明确 contentMode/比例约束。
- `ratioMap` 返回的是宽高比。动态换图或改变比例后，要确保 intrinsic size 被重新计算。
- 纯展示渐变使用 `GradientLabel` 或普通视图承载图层；只有确实有点击/选择语义时才使用 `GradientControl`。
- `ShapeView.path` 是外部给定的几何路径，bounds 变化时调用方需重算；非对称圆角优先用会随 bounds 更新的 `RoundedView`。
- `RatingControl.accuracy` 的合法范围是 `(0, 1]`，`weight` 表示每颗星的分值；业务赋值前先统一分值单位，避免把星数和总分混用。

## 13. 轮播与分页

源码位置：
- `SwifterKnife/Classes/Views/CarouselView.swift`

### 能力说明

- `CarouselView` / `CarouselViewCell`
  以少量自定义 cell 实现横向或纵向无限循环，支持 `itemsCount`、`currentIndex`、`scrollToIndex`、`forward`、`backward` 和滚动状态查询。
- `CarouselView.ScrollDirection`
  在初始化时固定 `.horizontal` 或 `.vertical`，不作为运行期切换项。
- `CarouselViewDelegate`
  提供点击，以及 cell `willAppear` / `didAppear` / `willDisappear` / `didDisappear` 生命周期回调，调用方在回调中按逻辑索引刷新 cell 内容。
- `ATPageView`
  基于 `UICollectionView` 的整页分页容器，支持横/纵方向、类型安全 cell 注册出队、`selectedIndex`、前后翻页和滚动开关。
- `ATPageViewDelegate`
  负责返回指定索引的 cell，并可监听点击与选中页变化。

### 适用场景

- 少量卡片需要无限循环、正反向程序化翻页或精确的出现/消失回调：使用 `CarouselView`。
- 常规有限分页、页面数量较多且希望复用 collection cell：使用 `ATPageView`。

### 使用建议

- `CarouselViewCell` 在 `setup()` 中搭稳定结构，在 delegate 的生命周期回调里根据 index 填数据；不要为每个索引创建不同 cell 子类。
- `CarouselView` 的无限循环模型要求至少两个 item；只有 0/1 个内容时使用普通视图或有限分页容器。
- 使用 `ATPageView` 时，cell 必须同时继承 `UICollectionViewCell` 并遵循 `Reusable`，先 `registerCellType` 再在 delegate 中 `dequeueReusableCell(for:)`。
- 两个容器都需要确定的 bounds 才能计算分页尺寸。旋转或运行时改变尺寸的页面要专项验证当前实现的重新布局行为。
- 复杂自动轮播时用 `Timer` 扩展驱动 `forward()`，并在页面离开、后台或用户拖动时暂停，避免计时器与手势争抢。

## 14. 异步、计时与调用频控

> `Promise` 在本知识库中标记为过时技术。新代码优先使用 Swift Concurrency 的 `async/await`；需要响应式事件流、状态组合或背压语义时优先使用 Combine。这里保留 Promise 索引，主要用于识别、维护和逐步迁移存量代码。该标记是工程使用建议，不表示当前源码已经通过 `@available(..., deprecated)` 添加编译器弃用标记。

源码位置：
- `SwifterKnife/Classes/Utility/Promise/Promise.swift`
- `SwifterKnife/Classes/Utility/Promise/Promise+Extras.swift`
- `SwifterKnife/Classes/Utility/Limiter.swift`
- `SwifterKnife/Classes/Utility/SwiftyTimer.swift`
- `SwifterKnife/Classes/Utility/Funcs.swift`

### 能力说明

- `Promise<Value>`
  支持 resolve/reject、`map`、`flatMap`、`asyncFlatMap`、`reduce`、`delay`、错误映射与恢复、状态查询，以及 `then` / `catchs` / `finally` 链式处理。
- `Promise.AsyncResult` / `Promise.repeatWhile`
  用 `.fulfill`、`.reject`、`.retry(after:)` 表达异步轮询下一步；`PromiseError` 提供 timeout、missed、empty 通用错误。
- `Promises`
  提供 `all`、`allSettled`、`race`、`any`、`zip`、`retry`、`timeout`、`asyncMap` 等组合操作；`StepError`、`IndexError` 为链路和批任务保留失败位置。
- `ExecutionContext` / `InvalidatableQueue`
  控制回调执行队列，并允许在对象生命周期结束或任务作废时阻止尚未执行的回调。
- Promise 类型别名
  `AnyPromise`、`VoidPromise`、`BoolPromise`、`IntPromise`、`StringPromise`、`DataPromise`、`DictPromise`、`ArrayPromise`、`JSONPromise` 与 `SomeValue` 用于减少常见签名噪音。
- `SyncLimiter`
  `TimedLimiter` 与 `CountedLimiter` 的共同同步执行接口。
- `TimedLimiter`
  固定时间窗口内只允许执行一次；`CountedLimiter` 只允许执行指定次数；两者都可 `reset()`。
- `DebouncedLimiter` / `debounced`
  对高频调用做防抖，只执行最后一次任务，可指定队列并重置。
- `Timer` 扩展
  `after` / `every` 创建并启动一次性或循环 timer；`new(after:)` / `new(every:)` 只创建，配合 `start`、`at_pause`、`at_resume` 控制生命周期。
- `TimeInterval` 扩展
  提供 `.millisecond`、`.seconds`、`.minutes`、`.hours`、`.days` 等可读单位。
- `WeakProxy`
  为 Timer、DisplayLink 等 target-selector API 弱持有真实 target，降低循环引用风险。

### 适用场景

- 维护现有 Promise 链，或迁移前需要理解其依赖、并行、竞速、重试、超时和错误恢复行为。
- 搜索输入、按钮连点、埋点或滚动回调需要节流/防抖。
- 页面轮播、倒计时、延迟动作需要可暂停、恢复或避免强引用 target 的计时器。

### 使用建议

- 新增一次性异步任务、并行任务、超时、重试和取消流程优先使用 `async/await`、`Task`、`TaskGroup` 等 Swift Concurrency 能力。
- 持续事件流、多个状态源组合、节流/防抖等响应式链路优先使用 Combine；若只是局部按钮防连点，仍可直接使用本章的 limiter，避免为简单问题引入完整流式链路。
- `Promise` 仅用于存量代码维护或无法立即迁移的边界适配。不要在同一条短链路中反复桥接 Promise、Combine publisher 和 async function；迁移时应选择一个边界一次性转换。
- `awaitCompleted` 属于阻塞等待，禁止在主线程调用；UI 更新回调明确落到主线程执行上下文。
- `Promises.all` 适合全部成功才继续，允许部分失败时用 `allSettled`；需要标出失败任务索引时保留 `IndexError`。
- 节流选择 `TimedLimiter`，累计次数限制选择 `CountedLimiter`，停止输入后再执行选择 `DebouncedLimiter`。
- 循环 timer 的持有方负责失效或暂停；使用 owner 版本或 `WeakProxy` 只能解决 target 强引用问题，不能替代完整生命周期管理。

## 15. 通用工具与数据设施

源码位置：
- `SwifterKnife/Classes/Utility/AttributedString.swift`
- `SwifterKnife/Classes/Utility/DeinitObserver.swift`
- `SwifterKnife/Classes/Utility/Haptic.swift`
- `SwifterKnife/Classes/Utility/KeyboardObserver.swift`
- `SwifterKnife/Classes/Utility/PropertyWrapper.swift`
- `SwifterKnife/Classes/Utility/Random.swift`
- `SwifterKnife/Classes/Utility/Regex.swift`
- `SwifterKnife/Classes/Utility/Builtlns/Deque.swift`
- `SwifterKnife/Classes/Utility/Builtlns/Queue.swift`
- `SwifterKnife/Classes/Utility/Builtlns/Stack.swift`
- `SwifterKnife/Classes/Utility/Builtlns/WrapCollection.swift`
- `SwifterKnife/Classes/Tiger/SwiftyJSON.swift`
- `SwifterKnife/Classes/Utility/SandBox.swift`

### 能力说明

- `Attributes` / `AttributedStringBuilder` / `attributed {}`
  链式配置字体、颜色、字距、描边、链接、段落样式等属性，组合普通字符串与 attributed string，并提供子串局部修改和文本测量。
- `Regex`
  对 `NSRegularExpression` 做值类型封装，支持匹配、首个匹配、计数、split、替换，以及 `Match` / `Match.Group` / `Split` 结果访问；可用字符串字面量创建。
- `Randomizable` / `Random`
  为数值、日期、字符串和颜色提供范围随机与统一入口。
- `Haptic`
  通过 `ImpactStyle` 和 `NotifyType` 统一 impact、notification、selection 反馈及轻量系统振动。
- `KeyboardEvent` / `KeyboardObserver`
  `KeyboardEvent.Name` 表示六类通知，`KeyboardObserver.State` 表示当前阶段；事件会解析键盘 frame、动画曲线和时长，`UIView.keyboardKeepSpaceClosure` 可让当前输入视图与键盘保持指定距离。
- `observeDeinit`
  给对象关联析构回调，可选择只注册一次或绑定回执对象，适合验证生命周期和清理旁路资源。
- 属性包装器
  `Clamping`（以 `@Clamping` 使用）把值限制在闭区间；`Trimed`（以 `@Trimed` 使用）对可选字符串自动去首尾空白并把空串变为 nil；`StashClosure` / `Stash1Closure` / `Stash2Closure` 暂存一次性闭包并支持调用后清空。
- `Stack` / `Queue` / `Deque`
  分别提供 LIFO、FIFO 和双端队列操作，并支持序列遍历与数组字面量初始化。
- `WeakBox` / `WeakArray` / `WeakSet` / `WeakDictionary`
  在集合中弱持有对象；底层 `WrapContainerType`、`WrapCollection`、`WrapDictionary` 保留近似标准集合接口，并可清理已释放对象留下的 nil。
- `JSON`
  对任意 JSON 对象提供类型枚举、路径/大小写不敏感/多 key 下标、合并、遍历、序列化，以及 string、number、bool、array、dictionary、URL、CGRect 等可选值和默认值访问。
- JSON 配套类型
  `JSONType` 描述值类型，`JSONError` 描述错误，`JSONSubscriptType` / `JSONKey` 支撑字符串和整数路径下标，`Index` / `JSONRawIndex` 支撑 Collection 遍历。
- `SandBox` / `Folder`
  提供目录枚举、创建、删除、移动、复制、重命名、读写、搜索、统计、磁盘空间查询和常用沙盒目录语义。

### 适用场景

- 构造富文本、统一段落属性、查找并修改特定子串样式。
- 做输入校验、文本提取替换、测试数据生成、触感反馈和键盘跟随动画。
- 需要简单栈/队列，或 observer/delegate 等对象集合不能强持有成员。
- 处理松散 JSON、兼容多个后端 key、查看或维护 App 沙盒文件。

### 使用建议

- 富文本优先用 `Attributes` 收拢同一段样式，用 `attributed {}` 表达多段组合；动态文本测量使用库内像素向上取整方法，减少裁切。
- 正则表达式可复用时缓存 `Regex` 实例；普通固定前后缀或单字符判断优先使用 `String` 扩展，不必上正则。
- `keyboardKeepSpaceClosure` 通过 transform 移动视图，适合轻量页面；复杂滚动表单优先更新 scroll view inset 或约束，避免和其他 transform 动画冲突。
- `observeDeinit` 不用于承载必须可靠落盘的业务逻辑；析构时机不应成为业务正确性的前提。
- 弱引用集合读取时可能包含已释放对象产生的 nil 语义，业务消费前要清理或过滤；必须保持成员存活时使用普通强引用集合。
- `JSON.xxxValue` 会返回类型默认值，缺字段与合法默认值难以区分；校验型业务使用可选访问器并检查 `isValid` / `error`。
- `SandBox` 含删除、覆盖、移动等破坏性操作，先通过 `fileExists`、目录边界和目标路径做确认；业务层不要把未校验的外部字符串直接当操作路径。

## 16. 屏幕调试与浮层

源码位置：
- `SwifterKnife/Classes/ScreenUtils/SKWindow.swift`
- `SwifterKnife/Classes/ScreenUtils/LogViewController.swift`
- `SwifterKnife/Classes/ScreenUtils/OptionsViewController.swift`
- `SwifterKnife/Classes/ScreenUtils/_SKFoldVC.swift`
- `SwifterKnife/Classes/ScreenUtils/PopContainer.swift`

其中 `SKWindow`、`LogViewController`、`OptionsViewController`、`_SKFoldVC` 是内部实现；业务侧使用公开的 `SKS`、`ScreenLogLevel`、`SKSOptionHandler` 和 `PopContainer`。

### 能力说明

- `SKS`
  通过独立高层级 window 提供可拖动的屏幕调试入口；`isEnable` 控制入口，`isPresented` 控制面板，`log` 写入分级/带 tags 日志，`makeScreenOptions` 注册自定义调试选项。
- `ScreenLogLevel`
  提供 normal、info、warn、success、error 五个屏幕日志等级。
- `SKSOptionHandler`
  通过 `addOption(_:action:)` 向内置“选项”页增加调试动作；默认已包含沙盒浏览入口。
- `PopContainer`
  把任意内容视图显示为带上/下箭头的气泡，通过 `Config` 配置可用区域、内容边距、箭头尺寸、与来源间距、背景、描边、圆角、箭头圆角和 `ArrowDirection`。
- `ConstraintSupport` / `SKConstraintMaker`
  为内部调试 UI 和部分 Views 提供一组基于 NSLayoutAnchor 的轻量 `doConstraints {}` builder；`ConstraintBuilder` 是约束数组 result builder 别名，包括等宽高、边缘、中心和固定尺寸约束。

### 适用场景

- Debug/TestFlight 环境需要设备内查看日志、浏览沙盒或触发项目自定义诊断动作。
- 提示气泡、解释浮层、锚定某个来源视图的轻量 popover。

### 使用建议

- `SKS` 是开发诊断设施，不作为用户正式功能入口；项目层应按构建环境决定是否启用，并避免日志包含密钥、token 或个人敏感数据。
- `SKS.makeScreenOptions` 的 action 会拿到调试控制器，适合 push 诊断页或执行可逆检查；破坏数据的动作必须二次确认。
- `PopContainer.show` 依赖内容 Auto Layout 算出自身尺寸，内容视图必须有完整的水平和垂直尺寸来源；显示前确认目标 rect 已换算到正确父视图坐标系。
- `PopContainer` 不内建点击外部关闭、队列管理或无障碍语义，业务需要这些能力时在上层统一补齐。
- 项目页面布局仍以 SnapKit 为主；`doConstraints` 适合库内已有代码或非常简单的同父视图约束，不在同一视图上混用两套难以追踪的约束写法。

## 场景化查阅索引

遇到下面这些需求时，可以直接回到对应章节：

1. 想把创建视图、配置属性写得更紧凑：看“链式初始化与简化语法”
2. 想统一尺寸适配、安全区、导航栏高度：看“屏幕与尺寸适配”
3. 想快速拼一组带背景的 stack 卡片：看“UIKit 视图组织”
4. 想统一 table / collection 的注册和出队：看“列表复用”
5. 想取版本号、包信息、scheme、跳设置：看“App 运行时信息”
6. 想统一日志格式或临时测耗时：看“日志与调试”
7. 想支持语言切换或 RTL：看“多语言”
8. 想找 UIKit / Foundation / Swift 标准库的现成扩展：先看“Extension 总索引”
9. 想找 `UIView` 的现成辅助方法：看“UIKit 视图辅助扩展”
10. 想搭轻量网格或瀑布流视图：看“布局型容器”
11. 想让一组 stack 内容可滚动，或让标签自动换行：看“滚动、流式与分隔布局”
12. 想要带内边距的 label/button，或限制输入长度：看“文本、按钮与输入组件”
13. 想按图片比例自适应、画渐变/形状/非对称圆角或评分：看“图片、渐变、形状与交互组件”
14. 想做无限轮播或 collection 分页：看“轮播与分页”
15. 想组合异步任务、超时重试、节流防抖或管理 timer：看“异步、计时与调用频控”
16. 想构造富文本、用正则/随机/触感/键盘工具、处理 JSON 或沙盒：看“通用工具与数据设施”
17. 想在设备内查看日志、注册调试选项或显示箭头气泡：看“屏幕调试与浮层”

## 使用原则

1. 先复用已有能力，再新增项目内工具层。
2. 先用贴近 UIKit 的轻量封装，再考虑更重的抽象。
3. 通用问题优先沉淀回基础库，业务层只补业务语义。
