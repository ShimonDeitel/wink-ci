import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: WinkStore
    @EnvironmentObject private var purchases: PurchaseManager
    @AppStorage("wink_haptics_enabled") private var hapticsEnabled: Bool = true
    @AppStorage("wink_auto_relock") private var autoRelock: Bool = true

    @State private var showingDeleteConfirm = false
    @State private var sheetMode: WinkSheetMode?

    var body: some View {
        NavigationStack {
            ZStack {
                WKTheme.backdrop.ignoresSafeArea()

                Form {
                    Section {
                        if purchases.isPro {
                            HStack {
                                Image(systemName: "checkmark.seal.fill").foregroundStyle(WKTheme.coralBright)
                                Text("Wink Pro unlocked")
                                    .foregroundStyle(WKTheme.ink)
                            }
                        } else {
                            Button {
                                sheetMode = .paywall
                            } label: {
                                HStack {
                                    Image(systemName: "star.fill").foregroundStyle(WKTheme.coralBright)
                                    Text("Unlock Wink Pro")
                                        .foregroundStyle(WKTheme.ink)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(WKTheme.inkFaded)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Section("Jokes") {
                        ForEach(store.jokes) { joke in
                            HStack {
                                Text(joke.title).foregroundStyle(WKTheme.ink).lineLimit(1)
                                Spacer()
                                Button {
                                    sheetMode = .edit(joke)
                                } label: {
                                    Image(systemName: "pencil.circle").foregroundStyle(WKTheme.inkFaded)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("editJoke_\(joke.title)")
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.deleteJoke(joke.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .accessibilityIdentifier("deleteJokeSwipe_\(joke.title)")
                            }
                        }
                        .onMove { source, destination in
                            store.moveJokes(from: source, to: destination)
                        }

                        Button {
                            if store.canAddJoke(isPro: purchases.isPro) {
                                sheetMode = .add
                            } else {
                                sheetMode = .paywall
                            }
                        } label: {
                            Label("Add Inside Joke", systemImage: "plus.circle")
                                .foregroundStyle(WKTheme.coralBright)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("settingsAddJokeButton")

                        if !purchases.isPro {
                            Text("\(store.jokes.count)/\(WinkStore.freeJokeLimit) free jokes used")
                                .font(.caption)
                                .foregroundStyle(WKTheme.inkFaded)
                        }
                    }

                    Section("Preferences") {
                        Toggle(isOn: $hapticsEnabled) {
                            Label("Haptics", systemImage: "hand.tap.fill")
                                .foregroundStyle(WKTheme.ink)
                        }
                        .tint(WKTheme.coral)
                        .onChange(of: hapticsEnabled) { _, newValue in
                            Haptics.enabled = newValue
                        }

                        Toggle(isOn: $autoRelock) {
                            Label("Auto-relock when leaving app", systemImage: "lock.rotation")
                                .foregroundStyle(WKTheme.ink)
                        }
                        .tint(WKTheme.coral)

                        Button {
                            Task { await purchases.restore() }
                        } label: {
                            Label("Restore Purchases", systemImage: "arrow.clockwise")
                                .foregroundStyle(WKTheme.ink)
                        }
                        .buttonStyle(.plain)
                    }

                    Section("About") {
                        Link(destination: URL(string: "https://shimondeitel.github.io/wink-site/privacy.html")!) {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(WKTheme.ink)
                        }
                        Link(destination: URL(string: "https://shimondeitel.github.io/wink-site/support.html")!) {
                            Label("Support", systemImage: "questionmark.circle")
                                .foregroundStyle(WKTheme.ink)
                        }
                        Link(destination: URL(string: "mailto:s0533495227@gmail.com")!) {
                            Label("Contact Support", systemImage: "envelope.fill")
                                .foregroundStyle(WKTheme.ink)
                        }
                        HStack {
                            Text("Version").foregroundStyle(WKTheme.ink)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                                .foregroundStyle(WKTheme.inkFaded)
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Delete All Data", systemImage: "trash.fill")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar { EditButton() }
            .sheet(item: $sheetMode) { mode in
                switch mode {
                case .paywall:
                    PaywallView().environmentObject(purchases)
                case .add, .edit:
                    JokeEditSheet(mode: mode) { title, story, withWhom in
                        switch mode {
                        case .add:
                            store.addJoke(title: title, story: story, withWhom: withWhom, isPro: purchases.isPro)
                        case .edit(let j):
                            store.updateJoke(j.id, title: title, story: story, withWhom: withWhom)
                        case .paywall:
                            break
                        }
                    }
                }
            }
            .alert("Delete All Data?", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) {
                    store.deleteAllData()
                }
            } message: {
                Text("This permanently removes every inside joke. This cannot be undone.")
            }
        }
        .dismissKeyboardOnTap()
    }
}

#Preview {
    SettingsView()
        .environmentObject(WinkStore())
        .environmentObject(PurchaseManager())
}
