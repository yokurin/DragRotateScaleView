# DragRotateScaleView

Draggable, Rotatable, Scalable View

[![iOS tests](https://github.com/yokurin/DragRotateScaleView/actions/workflows/ci.yml/badge.svg)](https://github.com/yokurin/DragRotateScaleView/actions/workflows/ci.yml)
[![Version](https://img.shields.io/cocoapods/v/DragRotateScaleView.svg?style=flat)](https://cocoapods.org/pods/DragRotateScaleView)
[![License](https://img.shields.io/cocoapods/l/DragRotateScaleView.svg?style=flat)](https://cocoapods.org/pods/DragRotateScaleView)
[![Platform](https://img.shields.io/cocoapods/p/DragRotateScaleView.svg?style=flat)](https://cocoapods.org/pods/DragRotateScaleView)

<div align="center"><img src="./Capture/demo.gif" width="400px"></div>

## Example

To run the example project, clone the repo, and run `pod install` from the Example directory first.

Open `Example/DragRotateScaleView.xcworkspace` and run `DragRotateScaleView-Example` to see a simple demonstration.

## DragRotateScaleViewDelegate

```swift
protocol DragRotateScaleViewDelegate: AnyObject {
    func willPanGesture(_ sender: UIPanGestureRecognizer, view: DragRotateScaleView)
    func didPanGesture(_ sender: UIPanGestureRecognizer, view: DragRotateScaleView)

    func willPinchGesture(_ sender: UIPinchGestureRecognizer, view: DragRotateScaleView)
    func didPinchGesture(_ sender: UIPinchGestureRecognizer, view: DragRotateScaleView)

    func willRotateGesture(_ sender: UIRotationGestureRecognizer, view: DragRotateScaleView)
    func didRotateGesture(_ sender: UIRotationGestureRecognizer, view: DragRotateScaleView)

    func doubleTapGesture(_ sender: UITapGestureRecognizer, view: DragRotateScaleView)

    func longPressGesture(_ sender: UILongPressGestureRecognizer, view: DragRotateScaleView)
}
```

## Requirements

- iOS 8.0+
- CocoaPods/source integration: Swift 4.2+ (Xcode 10.0+)
- Swift Package Manager integration and tests: Swift 5.3+ (Xcode 12.0+)

The library's deployment target remains iOS 8.0. CI builds and tests with Xcode 16.4
on an iOS 18.5 simulator, using that toolchain's supported iOS 12.0 deployment
target. CI selects or creates a compatible simulator and installs its runtime if
the runner is missing it. Historical Xcode and iOS versions are not covered by CI.

## Installation

### Swift Package Manager

In Xcode, add `https://github.com/yokurin/DragRotateScaleView.git` as a package
dependency and select the `DragRotateScaleView` product. Until a release containing
`Package.swift` is tagged, select the `master` branch rather than the existing
`0.1.0` tag.

For a package manifest:

```swift
.package(url: "https://github.com/yokurin/DragRotateScaleView.git", .branch("master"))
```

### CocoaPods

DragRotateScaleView is available through [CocoaPods](https://cocoapods.org). To install
it, simply add the following line to your Podfile:

```ruby
pod 'DragRotateScaleView'
```

This installs the published pod. To use changes on `master` before the next release:

```ruby
pod 'DragRotateScaleView', :git => 'https://github.com/yokurin/DragRotateScaleView.git', :branch => 'master'
```

## Gesture behavior

The built-in pan, pinch, and rotation recognizers can run together, so users can
move, resize, and rotate a view in one gesture. This policy applies only to those
three recognizers; it does not enable simultaneous recognition with custom
recognizers, taps, long presses, or a parent scroll view.

The delegate is held weakly. All delegate methods have default implementations, so
implement only the callbacks you need. The `will` and `did` callbacks run before
and after each gesture update, respectively.

`rotation` and `rotated(by:)` use **radians**:

```swift
view.rotated(by: .pi / 4) // Add 45 degrees, preserving scale and translation.
```

`rotation` accumulates rotations applied by the built-in gesture and `rotated(by:)`.
Setting `view.transform` directly does not update it.

## Tests

Open `Package.swift` in Xcode, select the package's test scheme and an iOS simulator,
then run **Product > Test**. Depending on Xcode's generated schemes, it is named
`DragRotateScaleView-Package` or `DragRotateScaleView`. The same regression tests
are also included in the example project's existing shared scheme.

From the repository root, with Xcode 16.4 and the iOS 18.5 runtime installed:

```sh
bash Scripts/test-package.sh
```

The script prints Xcode's available schemes and selects the package test scheme.
Set `DRAGROTATESCALEVIEW_TEST_DESTINATION` to choose another installed simulator.
The tests cover simultaneous-recognition boundaries, drag distance after scaling
and rotation, incremental transforms, delegate callback order, and weak ownership.
UIKit requires an iOS SDK; `swift test` on Linux or against the macOS SDK cannot run
this package's tests.

## Author

Tsubasa Hayashi, yoku.rin.99@gmail.com

## License

DragRotateScaleView is available under the MIT license. See the LICENSE file for more info.
