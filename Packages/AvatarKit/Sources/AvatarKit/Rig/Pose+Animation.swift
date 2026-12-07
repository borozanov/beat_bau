import SwiftUI

/// Lets SwiftUI interpolate a whole pose, so one animation moves every joint together.
extension Pose: VectorArithmetic {
    public mutating func scale(by rhs: Double) {
        self = scaled(by: rhs)
    }
}
