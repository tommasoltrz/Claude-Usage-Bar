import SwiftUI

struct TimeRangePicker: View {
    @Binding var selected: TimeRange

    var body: some View {
        Picker("Range", selection: $selected) {
            ForEach(TimeRange.allCases) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
    }
}
