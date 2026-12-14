# EllipsePageControl

[![CI](https://github.com/hackxhj/EllipsePageControl/actions/workflows/ci.yml/badge.svg)](https://github.com/hackxhj/EllipsePageControl/actions/workflows/ci.yml)
[![CocoaPods](https://img.shields.io/cocoapods/v/EllipsePageControl.svg)](https://cocoapods.org/pods/EllipsePageControl)
[![SwiftPM compatible](https://img.shields.io/badge/SwiftPM-compatible-brightgreen.svg)](https://swift.org/package-manager/)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A page control whose selected indicator is a stretched ellipse ("pill") instead of a round dot.
Written in Objective-C, works from Swift and Objective-C, supports iOS 15+ (older deployment targets can copy the two source files, which only need UIKit).

<img src="https://raw.githubusercontent.com/hackxhj/EllipsePageControl/master/123.png" alt="EllipsePageControl screenshot" title="EllipsePageControl">

椭圆 / 长方形的 PageControl 自定义控件（中文说明见文末）。

## Features

- Pill-shaped selected indicator with a smooth switching animation
- Tap any dot to jump to that page (delegate callback *and* `UIControlEventValueChanged`)
- Configurable dot sizes, spacing and colors, optional background image for the selected dot
- Dark Mode friendly default colors
- VoiceOver support (adjustable, announces "Page 2 of 5")
- `IB_DESIGNABLE` / `IBInspectable`: configure it in Interface Builder
- Swift Package Manager and CocoaPods

## Installation

### Swift Package Manager

In Xcode choose **File ▸ Add Package Dependencies…** and enter

```
https://github.com/hackxhj/EllipsePageControl
```

or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/hackxhj/EllipsePageControl", from: "0.1.0")
]
```

### CocoaPods

```ruby
pod 'EllipsePageControl', '~> 0.1'
```

### Manual

Copy `Sources/EllipsePageControl/EllipsePageControl.m` and `Sources/EllipsePageControl/include/EllipsePageControl.h` into your project.

## Usage

### Swift

```swift
import EllipsePageControl   // or: import UIKit + the bridging header when added manually

let pageControl = EllipsePageControl(frame: CGRect(x: 0, y: 80, width: view.bounds.width, height: 30))
pageControl.numberOfPages = 6
pageControl.currentColor = .systemOrange
pageControl.otherColor = .systemGray3
pageControl.currentControlWidth = 30        // make the selected dot wider
pageControl.controlSpacing = 10
pageControl.addTarget(self, action: #selector(pageChanged(_:)), for: .valueChanged)
view.addSubview(pageControl)

@objc func pageChanged(_ sender: EllipsePageControl) {
    scrollView.setContentOffset(CGPoint(x: scrollView.bounds.width * CGFloat(sender.currentPage), y: 0), animated: true)
}

// Keep it in sync while the user scrolls
func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
    pageControl.currentPage = Int(round(scrollView.contentOffset.x / scrollView.bounds.width))
}
```

### Objective-C

```objc
#import "EllipsePageControl.h"   // or @import EllipsePageControl; with SwiftPM

EllipsePageControl *pageControl = [[EllipsePageControl alloc] initWithFrame:CGRectMake(0, 80, self.view.bounds.size.width, 30)];
pageControl.numberOfPages = 6;
pageControl.delegate = self;
[self.view addSubview:pageControl];

#pragma mark EllipsePageControlDelegate

- (void)ellipsePageControlClick:(EllipsePageControl *)pageControl index:(NSInteger)clickIndex {
    // Called when the user taps a dot (and whenever currentPage is set)
}
```

## Properties

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| `numberOfPages` | `NSInteger` | 0 | Number of dots |
| `currentPage` | `NSInteger` | 0 | Selected page. Out-of-range values are ignored |
| `otherControlSize` | `CGSize` | 6 × 6 | Size of the unselected dots |
| `currentControlSize` | `CGSize` | 12 × 6 | Size of the selected dot |
| `currentControlWidth` | `CGFloat` | 12 | Shortcut to change only the width of the selected dot |
| `controlSpacing` | `CGFloat` | 8 | Spacing between the dots |
| `otherColor` | `UIColor` | system gray | Color of the unselected dots (`nil` resets to the default) |
| `currentColor` | `UIColor` | system orange | Color of the selected dot (`nil` resets to the default) |
| `currentBkImg` | `UIImage?` | `nil` | Image drawn inside the selected dot |
| `delegate` | `EllipsePageControlDelegate?` | `nil` | Receives `ellipsePageControlClick:index:` |

## Example project

Open `Example/EllipsePageControl.xcodeproj` to see four configurations side by side. Run the unit tests with

```
xcodebuild test -scheme EllipsePageControl -destination 'platform=iOS Simulator,name=iPhone 17'
```

## 中文说明

椭圆 / 长方形的 PageControl，选中的点是一个拉长的“胶囊”。支持 Swift Package Manager、CocoaPods，Swift 和 Objective-C 都可以使用。

- `currentControlWidth` / `currentControlSize`：修改选中点的宽度（对应 [issue #1](https://github.com/hackxhj/EllipsePageControl/issues/1)）
- `otherControlSize`、`controlSpacing`、`otherColor`、`currentColor`、`currentBkImg`：自定义其他点的大小、间距、颜色和选中点背景图
- 点击任意一个点可跳转到对应页面，既有 delegate 回调，也会触发 `UIControlEventValueChanged`
- 默认颜色适配深色模式，支持 VoiceOver，可在 Interface Builder 中直接设置

## License

MIT, see [LICENSE](LICENSE).
