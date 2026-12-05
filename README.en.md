# Utilities · PieChart

[Русский](README.md) · **English**

A Swift package providing a UIKit pie chart. [MyFinances](https://github.com/Kleshny77/MyFinances) uses it on the income and expense analysis screen.

## Add the package

The package requires Swift 6.1 or later and targets iOS 13 or later. Clone the repository and add it to Xcode as a local package. Select the **PieChart** library for your app target. For `MyFinances`, place the two repositories in the same parent directory.

```swift
import PieChart
import UIKit

let chart = PieChartView(frame: .zero)
chart.lineWidth = 12
chart.updateEntities([
    Entity(value: 75, label: "Transport"),
    Entity(value: 25, label: "Food")
], animated: false)
```

Add `chart` to the UIKit view hierarchy and use constraints to size it. The `updateEntities` method supports animation when refreshing the data.

See [Package.swift](Package.swift) for the product and target names. Public types are in [Sources/PieChart](Sources/PieChart).
