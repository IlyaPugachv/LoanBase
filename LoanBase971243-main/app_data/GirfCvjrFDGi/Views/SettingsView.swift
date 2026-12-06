import SwiftUI

struct SettingsView: View {
    @Binding var demoDataEnabled: Bool
    @AppStorage("analysisMode") private var analysisMode: String = AnalysisMode.balance.rawValue
    @State private var showResetToast = false
    internal let inspection = Inspection<Self>()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                SectionHeaderView(title: "Preferences", subtitle: "Control your ghost race", actionTitle: nil, action: nil)

                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Toggle(isOn: $demoDataEnabled) {
                            Text("Demo data")
                                .textStyle(.body)
                                .foregroundStyle(Color.textOnSecondary)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: Color.accentPrimary))
                        .accessibilityIdentifier("settings_demo_toggle")

                        VStack(alignment: .leading, spacing: Spacing.s) {
                            Text("Analysis")
                                .textStyle(.caption)
                                .foregroundStyle(Color.textOnSecondary)
                            analysisModeChips
                        }
                    }
                }

                GhostCard {
                    VStack(alignment: .leading, spacing: Spacing.m) {
                        Text("Utilities")
                            .textStyle(.body)
                            .foregroundStyle(Color.textOnSecondary)
                        Button(action: {
                            showResetToast = true
                        }) {
                            Text("Reset filters")
                                .textStyle(.button)
                                .foregroundStyle(Color.textOnAccent)
                                .frame(height: LayoutConstants.buttonHeight)
                                .frame(maxWidth: .infinity)
                                .background(Color.accentPrimary)
                                .cornerRadius(LayoutConstants.pillCornerRadius)
                        }
                        .accessibilityIdentifier("settings_reset_filters")
                        if showResetToast {
                            Text("Filters reset")
                                .textStyle(.caption)
                                .foregroundStyle(Color.textOnSecondary)
                        }
                    }
                }
            }
            .padding(Spacing.l)
        }
        .navigationTitle("Settings")
        .background(Color.surfacePrimary)
        .onReceive(inspection.notice) { inspection.visit(self, $0) }
    }

    private var analysisModeChips: some View {
        let selected = AnalysisMode(rawValue: analysisMode) ?? .balance
        return HStack(spacing: Spacing.s) {
            ForEach(AnalysisMode.allCases) { mode in
                FilterChip(title: mode.title, isSelected: selected == mode) {
                    analysisMode = mode.rawValue
                }
                .accessibilityIdentifier("settings_analysis_\(mode.rawValue)")
            }
        }
    }
}

enum AnalysisMode: String, CaseIterable, Identifiable {
    case balance
    case savings
    case discipline

    var id: String { rawValue }

    var title: String {
        switch self {
        case .balance: return "Balance"
        case .savings: return "Savings"
        case .discipline: return "Discipline"
        }
    }
}
