import UIKit

fileprivate extension UIView {
    func asImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(bounds: bounds)
        return renderer.image { context in
            layer.render(in: context.cgContext)
        }
    }
}

public final class PieChartView: UIView {
    public let viewModel = PieChartViewModel()
    
    public var entities: [Entity] = [] {
        didSet {
            prepareSegments()
            setNeedsDisplay()
        }
    }

    public var lineWidth: CGFloat = 8

    private struct Segment {
        let value: CGFloat
        let percentage: CGFloat
        let color: UIColor
        let label: String
    }
    private var segments: [Segment] = []
    private var rotationAnimation: CABasicAnimation?
    private var fadeAnimation: CAAnimationGroup?

    private static let segmentColors: [UIColor] = [
        .systemGreen,
        .systemYellow,
        .systemBlue,
        .systemPurple,
        .systemRed,
        .systemOrange
    ]
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }
    
    public func updateEntities(_ newEntities: [Entity], animated: Bool = true) {
        viewModel.updateEntities(newEntities)
        
        if animated {
            animateUpdate(to: newEntities)
        } else {
            entities = newEntities
        }
    }
    
    public func animateUpdate(to newEntities: [Entity]) {
        self.layer.removeAllAnimations()

        let snapshotView = UIImageView(image: self.asImage())
        snapshotView.frame = self.bounds
        self.addSubview(snapshotView)
        
        self.segments = []
        self.setNeedsDisplay()

        let duration: TimeInterval = 0.35

        UIView.animate(withDuration: duration, delay: 0, options: .curveEaseIn, animations: {
            snapshotView.transform = CGAffineTransform(rotationAngle: .pi)
            snapshotView.alpha = 0.0
        }, completion: { [weak self] _ in
            guard let self = self else { return }

            snapshotView.removeFromSuperview()

            self.entities = newEntities
            self.prepareSegments()
            
            self.setNeedsDisplay()

            self.alpha = 0.0
            self.transform = CGAffineTransform(rotationAngle: -.pi)

            UIView.animate(withDuration: duration, delay: 0, options: .curveEaseOut, animations: {
                self.transform = .identity
                self.alpha = 1.0
            }, completion: { [weak self] finished in
                if finished {
                    self?.transform = .identity
                }
            })
        })
    }

    private func prepareSegments() {
        let sorted = entities.sorted { $0.value > $1.value }
        let totalDecimal = sorted.reduce(Decimal(0)) { $0 + $1.value }
        guard totalDecimal > 0 else {
            segments = []
            return
        }

        var temp: [(value: Decimal, label: String)] = sorted.map { ($0.value, $0.label) }
        if temp.count > 5 {
            let othersSum = temp[5...].reduce(Decimal(0)) { $0 + $1.value }
            temp = Array(temp.prefix(5))
            temp.append((othersSum, "Остальные"))
        }

        let total = CGFloat((totalDecimal as NSDecimalNumber).doubleValue)
        segments = temp.enumerated().map { idx, pair in
            let v = CGFloat((pair.value as NSDecimalNumber).doubleValue)
            let pct = v / total
            let color = PieChartView.segmentColors[idx % PieChartView.segmentColors.count]
            return Segment(value: v, percentage: pct, color: color, label: pair.label)
        }
    }

    public override func draw(_ rect: CGRect) {
        guard !segments.isEmpty, let ctx = UIGraphicsGetCurrentContext() else { return }

        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 - lineWidth / 2

        var startAngle = -CGFloat.pi / 2
        for seg in segments {
            let endAngle = startAngle + 2 * .pi * seg.percentage
            ctx.setStrokeColor(seg.color.cgColor)
            ctx.setLineWidth(lineWidth)
            ctx.addArc(center: center,
                       radius: radius,
                       startAngle: startAngle,
                       endAngle: endAngle,
                       clockwise: false)
            ctx.strokePath()
            startAngle = endAngle
        }

        let fontSize: CGFloat = 12
        let font = UIFont.systemFont(ofSize: fontSize)
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .left
        let textAttrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.label,
            .paragraphStyle: paragraph
        ]

        let lines = segments.map { seg -> String in
            let p = Int((seg.percentage * 100).rounded())
            return "\(p)% \(seg.label)"
        }

        let circleDiameter: CGFloat = fontSize * 0.8
        let circleTextSpacing: CGFloat = 6
        let lineHeight = font.lineHeight + 4
        let totalHeight = lineHeight * CGFloat(lines.count)

        var originY = center.y - totalHeight / 2

        let legendWidth = radius * 1.5
        let originX = center.x - legendWidth / 2

        for (idx, line) in lines.enumerated() {
            let y = originY + CGFloat(idx) * lineHeight

            let circleRect = CGRect(
                x: originX,
                y: y + (lineHeight - circleDiameter) / 2,
                width: circleDiameter,
                height: circleDiameter
            )
            ctx.setFillColor(segments[idx].color.cgColor)
            ctx.fillEllipse(in: circleRect)

            let textX = originX + circleDiameter + circleTextSpacing
            let textRect = CGRect(
                x: textX,
                y: y,
                width: legendWidth - circleDiameter - circleTextSpacing,
                height: lineHeight
            )
            (line as NSString).draw(
                in: textRect,
                withAttributes: textAttrs
            )
        }
    }
    
    public func startAnimation() {
        viewModel.startAnimation()
        performRotationAnimation()
    }
    
    public func stopAnimation() {
        viewModel.stopAnimation()
        removeRotationAnimations()
    }
    
    private func performRotationAnimation() {
        guard !viewModel.entities.isEmpty else { return }
        
        let rotationAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
        rotationAnimation.fromValue = 0
        rotationAnimation.toValue = 2 * Double.pi
        rotationAnimation.duration = 4.0
        rotationAnimation.repeatCount = .infinity
        rotationAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
        
        let fadeOut1 = CABasicAnimation(keyPath: "opacity")
        fadeOut1.fromValue = 1.0
        fadeOut1.toValue = 0.0
        fadeOut1.beginTime = 2.0
        fadeOut1.duration = 0.3
        fadeOut1.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        let fadeIn1 = CABasicAnimation(keyPath: "opacity")
        fadeIn1.fromValue = 0.0
        fadeIn1.toValue = 1.0
        fadeIn1.beginTime = 2.3
        fadeIn1.duration = 0.3
        fadeIn1.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        let fadeOut2 = CABasicAnimation(keyPath: "opacity")
        fadeOut2.fromValue = 1.0
        fadeOut2.toValue = 0.0
        fadeOut2.beginTime = 4.0
        fadeOut2.duration = 0.3
        fadeOut2.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        let fadeIn2 = CABasicAnimation(keyPath: "opacity")
        fadeIn2.fromValue = 0.0
        fadeIn2.toValue = 1.0
        fadeIn2.beginTime = 4.3
        fadeIn2.duration = 0.3
        fadeIn2.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        let fadeGroup = CAAnimationGroup()
        fadeGroup.animations = [fadeOut1, fadeIn1, fadeOut2, fadeIn2]
        fadeGroup.duration = 4.6
        fadeGroup.repeatCount = .infinity
        
        layer.add(rotationAnimation, forKey: "rotation")
        layer.add(fadeGroup, forKey: "fade")
        
        self.rotationAnimation = rotationAnimation
        self.fadeAnimation = fadeGroup
    }
    
    private func removeRotationAnimations() {
        layer.removeAnimation(forKey: "rotation")
        layer.removeAnimation(forKey: "fade")
        layer.transform = CATransform3DIdentity
        layer.opacity = 1.0
        rotationAnimation = nil
        fadeAnimation = nil
    }
} 
