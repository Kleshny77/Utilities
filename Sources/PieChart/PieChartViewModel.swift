import Foundation

public final class PieChartViewModel {
    public var entities: [Entity] = []
    public var isAnimating: Bool = false
    public var lineWidth: CGFloat = 8
    
    public init() {}
    
    public func updateEntities(_ newEntities: [Entity]) {
        entities = newEntities
    }
    
    public func startAnimation() {
        guard !isAnimating && !entities.isEmpty else { return }
        isAnimating = true
    }
    
    public func stopAnimation() {
        isAnimating = false
    }
} 
