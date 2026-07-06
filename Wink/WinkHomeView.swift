import SwiftUI

struct WinkHomeView: View {
    @EnvironmentObject private var store: WinkStore
    @EnvironmentObject private var purchases: PurchaseManager

    @State private var sheetMode: WinkSheetMode?
    @State private var deletingJoke: InsideJoke?

    var body: some View {
        NavigationStack {
            ZStack {
                WKTheme.backdrop.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HStack {
                            Text("Wink")
                                .font(WKTheme.titleFont)
                                .foregroundStyle(WKTheme.ink)
                            Spacer()
                            Button {
                                if store.canAddJoke(isPro: purchases.isPro) {
                                    sheetMode = .add
                                } else {
                                    sheetMode = .paywall
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundStyle(WKTheme.coralBright)
                            }
                            .accessibilityIdentifier("addJokeButton")
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)

                        if store.jokes.isEmpty {
                            emptyState
                        } else {
                            VStack(spacing: 12) {
                                ForEach(store.jokes) { joke in
                                    JokeLockCard(
                                        joke: joke,
                                        onReveal: {
                                            Haptics.success()
                                            store.recordReveal(joke.id)
                                        },
                                        onEdit: { sheetMode = .edit(joke) },
                                        onDelete: {
                                            Haptics.warning()
                                            deletingJoke = joke
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 18)

                            if !purchases.isPro {
                                Text("Free plan: \(store.jokes.count)/\(WinkStore.freeJokeLimit) jokes vaulted")
                                    .font(.caption)
                                    .foregroundStyle(WKTheme.inkFaded)
                                    .padding(.horizontal, 18)
                            }
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationBarHidden(true)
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
            .confirmationDialog(
                "Remove \"\(deletingJoke?.title ?? "Joke")\"?",
                isPresented: Binding(
                    get: { deletingJoke != nil },
                    set: { if !$0 { deletingJoke = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Remove", role: .destructive) {
                    if let deletingJoke {
                        store.deleteJoke(deletingJoke.id)
                    }
                    deletingJoke = nil
                }
                Button("Cancel", role: .cancel) { deletingJoke = nil }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "lock.fill")
                .font(.system(size: 34))
                .foregroundStyle(WKTheme.inkFaded)
            Text("No inside jokes vaulted yet. Tap + to lock one away.")
                .font(.subheadline)
                .foregroundStyle(WKTheme.inkFaded)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

/// The quirky signature feature: each joke is shown as a locked card. A
/// long-press "unlocks" it with a spring animation (lock icon rotates open,
/// card flips to reveal the story) — a real hold-to-reveal gesture, not a
/// plain tap, so it feels like actually opening a vault.
private struct JokeLockCard: View {
    let joke: InsideJoke
    let onReveal: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var isUnlocked = false
    @State private var isPressing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: isUnlocked ? "lock.open.fill" : "lock.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isUnlocked ? WKTheme.sand : WKTheme.coralBright)
                    .rotationEffect(.degrees(isUnlocked ? -12 : 0))
                    .animation(.spring(response: 0.4, dampingFraction: 0.6), value: isUnlocked)

                Text(joke.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(WKTheme.ink)

                Spacer()

                if !joke.withWhom.isEmpty {
                    Text(joke.withWhom)
                        .font(.caption)
                        .foregroundStyle(WKTheme.inkFaded)
                }

                Menu {
                    Button(action: onEdit) {
                        Label("Edit", systemImage: "pencil")
                    }
                    Button(role: .destructive, action: onDelete) {
                        Label("Remove", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(WKTheme.inkFaded)
                        .padding(6)
                }
                .accessibilityIdentifier("jokeMenu_\(joke.title)")
            }

            if isUnlocked {
                Text(joke.story)
                    .font(.body)
                    .foregroundStyle(WKTheme.ink)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .accessibilityIdentifier("jokeStory_\(joke.title)")

                Text("Revealed \(joke.timesRevealed) time\(joke.timesRevealed == 1 ? "" : "s")")
                    .font(.caption2)
                    .foregroundStyle(WKTheme.inkFaded)
            } else {
                Text("Hold to unlock")
                    .font(.caption)
                    .foregroundStyle(WKTheme.inkFaded)
                    .accessibilityIdentifier("holdToUnlockLabel_\(joke.title)")
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(isPressing ? WKTheme.surfaceRaised : WKTheme.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(isUnlocked ? WKTheme.sand.opacity(0.5) : WKTheme.coral.opacity(0.35), lineWidth: 1.5)
        )
        .scaleEffect(isPressing ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isPressing)
        .contentShape(Rectangle())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(isUnlocked ? "unlockedJoke_\(joke.title)" : "lockedJoke_\(joke.title)")
        .onLongPressGesture(minimumDuration: 0.5, pressing: { pressing in
            isPressing = pressing
        }, perform: {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                isUnlocked.toggle()
            }
            if isUnlocked {
                onReveal()
            }
        })
    }
}

#Preview {
    WinkHomeView()
        .environmentObject(WinkStore())
        .environmentObject(PurchaseManager())
}
