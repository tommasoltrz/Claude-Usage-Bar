import SwiftUI

func colorForValue(_ value: Double) -> Color {
    switch value {
    case ..<50:  return .green
    case ..<75:  return .yellow
    case ..<90:  return .orange
    default:     return .red
    }
}
