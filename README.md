# Utilities · PieChart

**Русский** · [English](README.en.md)

Swift Package с круговой диаграммой на UIKit. Используется в экране анализа расходов и доходов [MyFinances](https://github.com/Kleshny77/MyFinances).

## Подключение

Требуется Swift 6.1 или новее. Минимальная целевая версия пакета — iOS 13. Склонируй репозиторий и добавь его в Xcode как локальный пакет. Выбери библиотеку **PieChart** для цели приложения. Для `MyFinances` достаточно положить оба репозитория в один родительский каталог.

```swift
import PieChart
import UIKit

let chart = PieChartView(frame: .zero)
chart.lineWidth = 12
chart.updateEntities([
    Entity(value: 75, label: "Транспорт"),
    Entity(value: 25, label: "Еда")
], animated: false)
```

Добавь `chart` в иерархию UIKit и задай размер через constraints. Для повторного обновления данных `updateEntities` поддерживает анимацию.

Имена продукта и цели можно проверить в [Package.swift](Package.swift). Публичные типы находятся в [Sources/PieChart](Sources/PieChart).
