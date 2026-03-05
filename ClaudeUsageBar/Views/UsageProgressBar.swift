import SwiftUI

struct UsageProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.separatorColor))
                RoundedRectangle(cornerRadius: 4)
                    .fill(colorForValue(value))
                    .frame(width: geo.size.width * min(value / 100, 1.0))
            }
        }
    }
}
