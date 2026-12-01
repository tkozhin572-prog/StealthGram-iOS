import Foundation
import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import TelegramUIPreferences
import ItemListUI
import PresentationDataUtils
import AccountContext
import UndoUI

private final class StealthGramSettingsArguments {
    let applyMaxPrivacy: () -> Void
    let toggleGhostRead: (Bool) -> Void
    let toggleGhostTyping: (Bool) -> Void
    let toggleGhostOnline: (Bool) -> Void
    let toggleScreenshotGuard: (Bool) -> Void
    let toggleStripMetadata: (Bool) -> Void
    let toggleLinkGuard: (Bool) -> Void
    let toggleRadar: (Bool) -> Void
    let openRadar: () -> Void

    init(
        applyMaxPrivacy: @escaping () -> Void,
        toggleGhostRead: @escaping (Bool) -> Void,
        toggleGhostTyping: @escaping (Bool) -> Void,
        toggleGhostOnline: @escaping (Bool) -> Void,
        toggleScreenshotGuard: @escaping (Bool) -> Void,
        toggleStripMetadata: @escaping (Bool) -> Void,
        toggleLinkGuard: @escaping (Bool) -> Void,
        toggleRadar: @escaping (Bool) -> Void,
        openRadar: @escaping () -> Void
    ) {
        self.applyMaxPrivacy = applyMaxPrivacy
        self.toggleGhostRead = toggleGhostRead
        self.toggleGhostTyping = toggleGhostTyping
        self.toggleGhostOnline = toggleGhostOnline
        self.toggleScreenshotGuard = toggleScreenshotGuard
        self.toggleStripMetadata = toggleStripMetadata
        self.toggleLinkGuard = toggleLinkGuard
        self.toggleRadar = toggleRadar
        self.openRadar = openRadar
    }
}

private enum StealthGramSection: Int32 {
    case overview
    case ghost
    case shields
    case radar
}

private enum StealthGramEntry: ItemListNodeEntry {
    case overviewHeader(String)
    case maxPrivacyAction(String)
    case overviewFooter(String)

    case ghostHeader(String)
    case ghostRead(String, Bool)
    case ghostTyping(String, Bool)
    case ghostOnline(String, Bool)

    case shieldsHeader(String)
    case screenshotGuard(String, Bool)
    case stripMetadata(String, Bool)
    case linkGuard(String, Bool)

    case radarHeader(String)
    case radarEnabled(String, Bool)
    case openRadar(String, String)
    case radarFooter(String)

    var section: ItemListSectionId {
        switch self {
        case .overviewHeader, .maxPrivacyAction, .overviewFooter:
            return StealthGramSection.overview.rawValue
        case .ghostHeader, .ghostRead, .ghostTyping, .ghostOnline:
            return StealthGramSection.ghost.rawValue
        case .shieldsHeader, .screenshotGuard, .stripMetadata, .linkGuard:
            return StealthGramSection.shields.rawValue
        case .radarHeader, .radarEnabled, .openRadar, .radarFooter:
            return StealthGramSection.radar.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
        case .overviewHeader: return 0
        case .maxPrivacyAction: return 1
        case .overviewFooter: return 2
        case .ghostHeader: return 3
        case .ghostRead: return 4
        case .ghostTyping: return 5
        case .ghostOnline: return 6
        case .shieldsHeader: return 7
        case .screenshotGuard: return 8
        case .stripMetadata: return 9
        case .linkGuard: return 10
        case .radarHeader: return 11
        case .radarEnabled: return 12
        case .openRadar: return 13
        case .radarFooter: return 14
        }
    }

    static func <(lhs: StealthGramEntry, rhs: StealthGramEntry) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! StealthGramSettingsArguments
        switch self {
        case let .overviewHeader(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .maxPrivacyAction(title):
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: title, kind: .generic, alignment: .center, sectionId: self.section, style: .blocks, action: {
                arguments.applyMaxPrivacy()
            })
        case let .overviewFooter(text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .ghostHeader(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .ghostRead(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleGhostRead(value)
            })
        case let .ghostTyping(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleGhostTyping(value)
            })
        case let .ghostOnline(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleGhostOnline(value)
            })
        case let .shieldsHeader(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .screenshotGuard(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleScreenshotGuard(value)
            })
        case let .stripMetadata(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleStripMetadata(value)
            })
        case let .linkGuard(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleLinkGuard(value)
            })
        case let .radarHeader(text):
            return ItemListSectionHeaderItem(presentationData: presentationData, text: text, sectionId: self.section)
        case let .radarEnabled(title, value):
            return ItemListSwitchItem(presentationData: presentationData, systemStyle: .glass, title: title, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleRadar(value)
            })
        case let .openRadar(title, countText):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, icon: PresentationResourcesSettings.timer, title: title, label: countText, sectionId: self.section, style: .blocks, action: {
                arguments.openRadar()
            })
        case let .radarFooter(text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

public func stealthGramSettingsController(context: AccountContext) -> ViewController {
    let config = StealthCoreConfig.shared
    let stateTick = ValuePromise<Int>(0, ignoreRepeated: false)
    let tickCounter = Atomic<Int>(value: 0)
    let bump: () -> Void = {
        let next = tickCounter.modify { $0 + 1 }
        stateTick.set(next)
    }

    var presentUndoImpl: ((String) -> Void)?
    var pushRadarImpl: (() -> Void)?

    let arguments = StealthGramSettingsArguments(
        applyMaxPrivacy: {
            config.enableMaximumPrivacyPreset()
            bump()
            presentUndoImpl?("Maximum Privacy Enabled (7/7 Shields)")
        },
        toggleGhostRead: { value in
            config.ghostReadReceipts = value
            bump()
        },
        toggleGhostTyping: { value in
            config.ghostTyping = value
            bump()
        },
        toggleGhostOnline: { value in
            config.ghostOnline = value
            bump()
        },
        toggleScreenshotGuard: { value in
            config.screenshotGuard = value
            bump()
        },
        toggleStripMetadata: { value in
            config.stripMediaMetadata = value
            bump()
        },
        toggleLinkGuard: { value in
            config.antiPhishingLinks = value
            bump()
        },
        toggleRadar: { value in
            config.radarEnabled = value
            bump()
        },
        openRadar: {
            pushRadarImpl?()
        }
    )

    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        stateTick.get()
    )
    |> deliverOnMainQueue
    |> map { presentationData, _ -> (ItemListControllerState, (ItemListNodeState, StealthGramSettingsArguments)) in
        let isRu = presentationData.strings.baseLanguageCode == "ru"
        let shieldsCount = config.activeShieldCount
        let eventsCount = StealthRadarStore.shared.events().count

        var entries: [StealthGramEntry] = []
        entries.append(.overviewHeader(isRu ? "СТАТУС ЗАЩИТЫ: \(shieldsCount)/7" : "PRIVACY STATUS: \(shieldsCount)/7 ACTIVE"))
        entries.append(.maxPrivacyAction(isRu ? "Включить максимум приватности (1 клик)" : "Enable Maximum Privacy (1-Click)"))
        entries.append(.overviewFooter(isRu
            ? "StealthGram для iOS работает без облачных трекеров и телеметрии."
            : "StealthGram for iOS runs locally with zero telemetry."))

        entries.append(.ghostHeader(isRu ? "РЕЖИМ ПРИЗРАКА" : "GHOST MODE"))
        entries.append(.ghostRead(isRu ? "Скрывать прочтение сообщений" : "Don't Send Read Receipts", config.ghostReadReceipts))
        entries.append(.ghostTyping(isRu ? "Скрывать статус набора / записи" : "Don't Send Typing Status", config.ghostTyping))
        entries.append(.ghostOnline(isRu ? "Всегда оставаться офлайн" : "Always Stay Offline", config.ghostOnline))

        entries.append(.shieldsHeader(isRu ? "ЩИТЫ БЕЗОПАСНОСТИ" : "SECURITY SHIELDS"))
        entries.append(.screenshotGuard(isRu ? "Защита от записи экрана" : "Screen Capture Curtain", config.screenshotGuard))
        entries.append(.stripMetadata(isRu ? "Очистка EXIF/GPS из фото" : "Strip EXIF/GPS Metadata", config.stripMediaMetadata))
        entries.append(.linkGuard(isRu ? "Очистка трекинг-ссылок" : "Anti-Phishing & Tracking Cleaner", config.antiPhishingLinks))

        entries.append(.radarHeader(isRu ? "РАДАР АКТИВНОСТИ" : "ACTIVITY RADAR"))
        entries.append(.radarEnabled(isRu ? "Записывать события активности" : "Log Activity Events", config.radarEnabled))
        entries.append(.openRadar(isRu ? "Открыть журнал радара" : "Open Activity Radar", "\(eventsCount)"))
        entries.append(.radarFooter(isRu
            ? "Протокол Telegram не передаёт тихие открытия профиля без действий, поэтому Радар фиксирует реальные серверные сигналы: набор в ЛС, чтение ваших сообщений, выход в онлайн, смену тега/имени и правки."
            : "Telegram servers never broadcast silent profile opens. Activity Radar logs real server signals: DM typing, message reads, online status, name/tag changes, and edits."))

        let controllerState = ItemListControllerState(
            presentationData: ItemListPresentationData(presentationData),
            title: .text("StealthGram"),
            leftNavigationButton: nil,
            rightNavigationButton: nil,
            backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back)
        )
        let listState = ItemListNodeState(
            presentationData: ItemListPresentationData(presentationData),
            entries: entries,
            style: .blocks,
            animateChanges: true
        )
        return (controllerState, (listState, arguments))
    }

    let controller = ItemListController(context: context, state: signal)
    presentUndoImpl = { [weak controller] text in
        guard let controller = controller else {
            return
        }
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        controller.present(UndoOverlayController(presentationData: presentationData, content: .info(title: nil, text: text, timeout: 2.0, customUndoText: nil), elevatedLayout: false, action: { _ in
            return false
        }), in: .current)
    }
    pushRadarImpl = { [weak controller] in
        guard let controller = controller else {
            return
        }
        (controller.navigationController as? NavigationController)?.pushViewController(stealthRadarController(context: context), animated: true)
    }
    return controller
}

private final class StealthRadarArguments {
    let clearEvents: () -> Void
    let openPeer: (Int64) -> Void

    init(clearEvents: @escaping () -> Void, openPeer: @escaping (Int64) -> Void) {
        self.clearEvents = clearEvents
        self.openPeer = openPeer
    }
}

private enum StealthRadarSection: Int32 {
    case actions
    case events
}

private enum StealthRadarEntry: ItemListNodeEntry {
    case clearButton(String)
    case emptyText(String)
    case eventItem(Int32, Int64, String, String)

    var section: ItemListSectionId {
        switch self {
        case .clearButton:
            return StealthRadarSection.actions.rawValue
        case .emptyText, .eventItem:
            return StealthRadarSection.events.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
        case .clearButton:
            return 0
        case .emptyText:
            return 1
        case let .eventItem(index, _, _, _):
            return 10 + index
        }
    }

    static func <(lhs: StealthRadarEntry, rhs: StealthRadarEntry) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: ItemListPresentationData, arguments: Any) -> ListViewItem {
        let arguments = arguments as! StealthRadarArguments
        switch self {
        case let .clearButton(title):
            return ItemListActionItem(presentationData: presentationData, systemStyle: .glass, title: title, kind: .destructive, alignment: .center, sectionId: self.section, style: .blocks, action: {
                arguments.clearEvents()
            })
        case let .emptyText(text):
            return ItemListTextItem(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .eventItem(_, peerId, title, subtitle):
            return ItemListDisclosureItem(presentationData: presentationData, systemStyle: .glass, title: title, label: subtitle, labelStyle: .text, sectionId: self.section, style: .blocks, action: {
                arguments.openPeer(peerId)
            })
        }
    }
}

public func stealthRadarController(context: AccountContext) -> ViewController {
    let stateTick = ValuePromise<Int>(0, ignoreRepeated: false)
    let tickCounter = Atomic<Int>(value: 0)

    var openPeerImpl: ((EnginePeer.Id) -> Void)?

    let arguments = StealthRadarArguments(
        clearEvents: {
            StealthRadarStore.shared.clear()
            let next = tickCounter.modify { $0 + 1 }
            stateTick.set(next)
        },
        openPeer: { rawPeerId in
            openPeerImpl?(EnginePeer.Id(rawPeerId))
        }
    )

    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        stateTick.get()
    )
    |> deliverOnMainQueue
    |> map { presentationData, _ -> (ItemListControllerState, (ItemListNodeState, StealthRadarArguments)) in
        let isRu = presentationData.strings.baseLanguageCode == "ru"
        let events = StealthRadarStore.shared.events()
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"

        var entries: [StealthRadarEntry] = []
        if !events.isEmpty {
            entries.append(.clearButton(isRu ? "Очистить журнал радара" : "Clear Activity Log"))
            for (index, event) in events.prefix(120).enumerated() {
                let timeStr = formatter.string(from: Date(timeIntervalSince1970: TimeInterval(event.timestamp)))
                let kindLabel = "\(timeStr) • \(event.kind.label)"
                entries.append(.eventItem(Int32(index), event.peerId, event.peerTitle, kindLabel))
            }
        } else {
            entries.append(.emptyText(isRu
                ? "Событий пока нет. Радар автоматически запишет набор текста в ЛС, прочтение ваших сообщений, выход в онлайн, смену имени и правки сообщений."
                : "No events logged yet. Activity Radar automatically captures DM typing, read receipts, online transitions, name updates, and edited messages."))
        }

        let controllerState = ItemListControllerState(
            presentationData: ItemListPresentationData(presentationData),
            title: .text(isRu ? "Радар активности" : "Activity Radar"),
            leftNavigationButton: nil,
            rightNavigationButton: nil,
            backNavigationButton: ItemListBackButton(title: presentationData.strings.Common_Back)
        )
        let listState = ItemListNodeState(
            presentationData: ItemListPresentationData(presentationData),
            entries: entries,
            style: .blocks,
            animateChanges: true
        )
        return (controllerState, (listState, arguments))
    }

    let controller = ItemListController(context: context, state: signal)
    openPeerImpl = { [weak controller] peerId in
        guard let controller = controller, let navigationController = controller.navigationController as? NavigationController else {
            return
        }
        let _ = (context.engine.data.get(TelegramEngine.EngineData.Item.Peer.Peer(id: peerId))
        |> deliverOnMainQueue).start(next: { peer in
            if let peer = peer {
                context.sharedContext.navigateToChatController(NavigateToChatControllerParams(
                    navigationController: navigationController,
                    context: context,
                    chatLocation: .peer(peer)
                ))
            }
        })
    }
    return controller
}
