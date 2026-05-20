import SwiftUI
import SwiftData

struct AlarmListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AlarmStore.self) private var store
    @State private var showAddAlarm = false
    @State private var editingAlarm: Alarm?

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            Group {
                if store.alarms.isEmpty {
                    emptyState
                } else {
                    alarmList
                }
            }
            .navigationTitle("VolAlarm")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: AddEditAlarmView(mode: .create)) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(item: $editingAlarm) { alarm in
                AddEditAlarmView(mode: .edit(alarm))
            }
            .fullScreenCover(isPresented: $store.showOnboarding) {
                OnboardingView {
                    store.completeOnboarding()
                }
            }
            .overlay {
                if store.ringingAlarm != nil {
                    AlarmRingingView(
                        onDismiss: { store.dismissRingingAlarm() },
                        onSnooze: { store.snoozeRingingAlarm() }
                    )
                }
            }
        }
        .onAppear {
            store.setup(modelContext: modelContext)
        }
        .task {
            await store.checkReliability()
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No Alarms",
            systemImage: "alarm.fill",
            description: Text("Tap + to add your first alarm with independent volume")
        )
    }

    private var alarmList: some View {
        List {
            if store.isSnoozing {
                Section {
                    HStack {
                        Image(systemName: "moon.zzz.fill")
                            .foregroundStyle(.orange)
                        Text("Snoozing")
                            .font(.subheadline.bold())
                        Spacer()
                        Text(store.snoozeCountdownText)
                            .font(.title3.bold().monospacedDigit())
                            .foregroundStyle(.orange)
                    }
                }
            }

            if !store.reliabilityIssues.isEmpty {
                ReliabilityBanner(issues: store.reliabilityIssues)
            }

            ForEach(store.alarms) { alarm in
                AlarmRowView(alarm: alarm) {
                    store.toggleAlarm(alarm)
                } onVolumeChange: { newVolume in
                    store.updateVolume(alarm: alarm, volume: newVolume)
                }
                .onTapGesture {
                    editingAlarm = alarm
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        store.deleteAlarm(alarm)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}
