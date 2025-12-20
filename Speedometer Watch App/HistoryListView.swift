import SwiftUI

struct HistoryListView: View {
    @ObservedObject var sessionStorage: SessionStorage

    var body: some View {
        Group {
            if sessionStorage.sessions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 32))
                        .foregroundColor(.secondary)
                    Text("No sessions yet")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            } else {
                List {
                    ForEach(sessionStorage.sessions) { session in
                        NavigationLink(destination: SessionDetailView(session: session)) {
                            SessionRowView(session: session)
                        }
                    }
                    .onDelete(perform: deleteSession)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("History")
    }

    private func deleteSession(at offsets: IndexSet) {
        for index in offsets {
            let session = sessionStorage.sessions[index]
            sessionStorage.delete(session)
        }
    }
}

struct SessionRowView: View {
    let session: Session

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(session.dateFormatted)
                .font(.system(size: 11, weight: .medium))
                .lineLimit(1)

            HStack(spacing: 8) {
                HStack(spacing: 2) {
                    Image(systemName: "timer")
                        .font(.system(size: 8))
                    Text(session.durationFormatted)
                        .font(.system(size: 10))
                }
                .foregroundColor(.secondary)

                HStack(spacing: 2) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 8))
                    Text(String(format: "%.1f", session.maxSpeed))
                        .font(.system(size: 10))
                }
                .foregroundColor(.green)

                Spacer()

                Text(String(format: "%.0fm", session.totalDistance))
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
