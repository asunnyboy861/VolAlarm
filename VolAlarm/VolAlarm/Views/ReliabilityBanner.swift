import SwiftUI

struct ReliabilityBanner: View {
    let issues: [ReliabilityIssue]
    @State private var isExpanded = false

    private var hasCritical: Bool {
        issues.contains { $0.severity == .critical }
    }

    var body: some View {
        Section {
            Button {
                withAnimation { isExpanded.toggle() }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: hasCritical ? "exclamationmark.triangle.fill" : "info.circle.fill")
                        .foregroundStyle(hasCritical ? .yellow : .orange)
                    Text(hasCritical ? "Alarm issues detected" : "Tap to review notices")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if isExpanded {
                ForEach(issues) { issue in
                    HStack(spacing: 10) {
                        Image(systemName: issue.icon)
                            .foregroundStyle(issue.severity == .critical ? .red : .yellow)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(issue.title)
                                .font(.subheadline.bold())
                            Text(issue.detail)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}
