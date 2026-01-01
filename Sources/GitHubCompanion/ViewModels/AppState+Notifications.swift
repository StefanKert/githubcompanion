import AppKit
import Foundation

extension AppState {
    func mapNotifications(_ notifications: [GitHubNotification]) -> [AttentionItem] {
        notifications.map { notification in
            AttentionItem(
                title: notification.subject.title,
                repo: notification.repository.fullName,
                kind: AttentionKind(reason: notification.reason),
                provider: .github,
                updatedAt: notification.updatedAt,
                threadId: notification.id,
                subjectUrl: notification.subject.url,
                subjectType: notification.subject.type,
                repositoryUrl: notification.repository.htmlUrl
            )
        }
        .sorted { $0.updatedAt > $1.updatedAt }
    }

    func sendNotificationsIfNeeded(items: [AttentionItem]) {
        let failing = items.filter { $0.kind == .failingChecks }
        let newItems = failing.filter { !lastNotifiedIds.contains($0.repo + $0.title) }
        guard !newItems.isEmpty else { return }
        for item in newItems.prefix(3) {
            notifier.send(
                title: "Failing checks",
                body: "\(item.repo) • \(item.title)",
                icon: .failingChecks
            )
            lastNotifiedIds.insert(item.repo + item.title)
        }
    }

    func hydrateAttentionCreators(for items: [AttentionItem]) async {
        let ids = Set(items.map(\.id))
        let currentIds = Set(attentionItems.map(\.id))
        guard ids == currentIds else { return }
        let updated = await fetchAttentionCreators(for: items)
        if updated != attentionItems {
            attentionItems = updated
        }
    }

    private func fetchAttentionCreators(for items: [AttentionItem]) async -> [AttentionItem] {
        let pendingItems = items.filter { $0.creator == nil && $0.subjectUrl != nil }
        guard !pendingItems.isEmpty else { return items }

        var updatedItems = items
        var updatedCache = subjectActorCache

        await withTaskGroup(of: (UUID, URL, AttentionCreator?).self) { group in
            for item in pendingItems {
                guard let subjectUrl = item.subjectUrl else { continue }
                if let cached = updatedCache[subjectUrl] {
                    group.addTask {
                        (item.id, subjectUrl, cached)
                    }
                } else {
                    let client = notificationActionClient
                    group.addTask {
                        let creator = try? await client.fetchSubjectCreator(subjectUrl)
                        return (item.id, subjectUrl, creator)
                    }
                }
            }

            for await (id, url, creator) in group {
                guard let creator else { continue }
                updatedCache[url] = creator
                if let index = updatedItems.firstIndex(where: { $0.id == id }) {
                    updatedItems[index] = updatedItems[index].withCreator(creator)
                }
            }
        }

        subjectActorCache = updatedCache
        return updatedItems
    }

    func openNotification(_ item: AttentionItem) async {
        if let subjectUrl = item.subjectUrl {
            do {
                if let htmlUrl = try await notificationActionClient.resolveSubjectHtmlUrl(subjectUrl) {
                    NSWorkspace.shared.open(htmlUrl)
                    return
                }
            } catch {
                logDebug("Open notification failed: \(error.localizedDescription)")
            }
        }
        NSWorkspace.shared.open(item.repositoryUrl)
    }

    func openChecks(_ item: AttentionItem) {
        let url = item.repositoryUrl.appendingPathComponent("actions")
        NSWorkspace.shared.open(url)
    }

    func markThreadRead(_ item: AttentionItem) async {
        do {
            try await notificationActionClient.markThreadRead(item.threadId)
            attentionItems.removeAll { $0.id == item.id }
            showToast("Marked as read.")
        } catch {
            logDebug("Mark read failed: \(error.localizedDescription)")
            showToast("Mark read failed.")
        }
    }

    func muteThread(_ item: AttentionItem) async {
        do {
            try await notificationActionClient.muteThread(item.threadId)
            attentionItems.removeAll { $0.id == item.id }
            showToast("Thread muted.")
        } catch {
            logDebug("Mute thread failed: \(error.localizedDescription)")
            showToast("Mute failed.")
        }
    }
}
