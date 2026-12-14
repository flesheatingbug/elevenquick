// Notifications: Do Not Disturb, the notification history shown in the popup,
// and (when no Plasma Notifications widget is around) the on-screen pop-ups.
// Loaded through a Loader so a missing module can't break the whole widget.
import QtQuick
import QtQml
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import ".."

Item {
    id: nb
    property int tick: 0

    // Set by main.qml once loaded.
    property var qs: null
    // Whether this widget should draw the on-screen pop-ups itself.
    property bool hostPopups: false

    NotificationManager.Settings {
        id: settings
        Component.onCompleted: if ("live" in settings) settings.live = true
    }
    property alias settings: settings

    // ------------------------------------------------------- do not disturb
    readonly property bool active: {
        nb.tick;
        const d = settings.notificationsInhibitedUntil;
        const timed = !!d && !isNaN(d) && d > new Date();
        return timed || !!settings.notificationsInhibitedByApplication;
    }
    // Everything that silences pop-ups, including full screen apps.
    readonly property bool inhibited: {
        if (!NotificationManager.Server.valid) return false;
        let on = active;
        if (settings.inhibitNotificationsWhenFullscreen && settings.fullscreenFocused) on = true;
        if (settings.inhibitNotificationsWhenScreensMirrored && settings.screensMirrored) on = true;
        return on;
    }
    onInhibitedChanged: if (hostPopups) NotificationManager.Server.inhibited = inhibited
    onHostPopupsChanged: if (hostPopups) NotificationManager.Server.inhibited = inhibited

    function toggle() {
        if (active) {
            settings.notificationsInhibitedUntil = undefined;
            try { settings.revokeApplicationInhibitions(); } catch (e) {}
        } else {
            const d = new Date();
            d.setFullYear(d.getFullYear() + 1);
            settings.notificationsInhibitedUntil = d;
        }
        settings.save();
        nb.tick++;
    }

    // Ticks every 4 s for the DND timer and the "5 min ago" labels.
    property date now: new Date()
    Timer { interval: 4000; running: true; repeat: true; onTriggered: { nb.tick++; nb.now = new Date(); } }

    // ------------------------------------------------------------- history
    readonly property bool serverValid: NotificationManager.Server.valid
    readonly property string serverOwner: {
        const o = NotificationManager.Server.currentOwner;
        return o && o.vendor ? (o.name || o.vendor) : "";
    }

    NotificationManager.Notifications {
        id: history
        showExpired: true
        showDismissed: true
        showJobs: false
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        groupMode: NotificationManager.Notifications.GroupDisabled
        ignoreBlacklistDuringInhibition: true
        blacklistedDesktopEntries: settings.historyBlacklistedApplications
        blacklistedNotifyRcNames: settings.historyBlacklistedServices
        urgencies: NotificationManager.Notifications.CriticalUrgency
                   | NotificationManager.Notifications.NormalUrgency
                   | (settings.lowPriorityHistory ? NotificationManager.Notifications.LowUrgency : 0)
    }
    property alias history: history

    readonly property int count: history.count
    // Unread, not counting what is on screen as a pop-up right now.
    readonly property int unread: Math.max(0, history.unreadNotificationsCount
                                              - (hostPopups ? popups.activeNotificationsCount : 0))

    function idx(row) { return history.index(row, 0); }
    function markAllRead() { history.lastRead = undefined; }   // reset to now
    function close(row) { history.close(idx(row)); }
    function activate(row, resident) {
        history.invokeDefaultAction(idx(row), NotificationManager.Notifications.None);
        if (!resident) history.close(idx(row));
    }
    function invoke(row, action, resident) {
        history.invokeAction(idx(row), action, NotificationManager.Notifications.None);
        if (!resident) history.close(idx(row));
    }
    function configure(row) { history.configure(idx(row)); }
    function clearAll() {
        history.clear(NotificationManager.Notifications.ClearExpired);
        for (let i = history.count - 1; i >= 0; i--) {
            const ix = idx(i);
            if (history.data(ix, NotificationManager.Notifications.ClosableRole)) history.close(ix);
        }
    }

    function ago(d) {
        nb.now;
        if (!d || isNaN(d)) return "";
        const s = Math.max(0, (nb.now - d) / 1000);
        if (s < 60) return i18n("Just now");
        if (s < 3600) return i18np("%1 min ago", "%1 min ago", Math.floor(s / 60));
        const today = new Date(nb.now); today.setHours(0, 0, 0, 0);
        if (d >= today) return Qt.formatTime(d, Qt.locale().timeFormat(Locale.ShortFormat));
        return Qt.locale().toString(d, "ddd ") + Qt.formatTime(d, Qt.locale().timeFormat(Locale.ShortFormat));
    }

    // -------------------------------------------------------------- pop-ups
    NotificationManager.Notifications {
        id: popups
        limit: nb.hostPopups ? Math.max(1, Math.ceil(nb.screenRect.height / (Kirigami.Units.gridUnit * 4))) : 0
        showExpired: false
        showDismissed: false
        showJobs: false
        showAddedDuringInhibition: false
        blacklistedDesktopEntries: settings.popupBlacklistedApplications
        blacklistedNotifyRcNames: settings.popupBlacklistedServices
        whitelistedDesktopEntries: nb.inhibited ? settings.doNotDisturbPopupWhitelistedApplications : []
        whitelistedNotifyRcNames: nb.inhibited ? settings.doNotDisturbPopupWhitelistedServices : []
        sortMode: NotificationManager.Notifications.SortByTypeAndUrgency
        sortOrder: Qt.AscendingOrder
        groupMode: NotificationManager.Notifications.GroupDisabled
        urgencies: {
            let u = 0;
            if (!nb.inhibited || settings.criticalPopupsInDoNotDisturbMode) u |= NotificationManager.Notifications.CriticalUrgency;
            if (!nb.inhibited) u |= NotificationManager.Notifications.NormalUrgency;
            if (!nb.inhibited && settings.lowPriorityPopups) u |= NotificationManager.Notifications.LowUrgency;
            return u;
        }
    }

    readonly property rect screenRect: qs ? qs.screenRect : Qt.rect(0, 0, 0, 0)
    readonly property int popupWidth: Kirigami.Units.gridUnit * 20
    readonly property int edge: Kirigami.Units.gridUnit
    onScreenRectChanged: Qt.callLater(positionPopups)

    Instantiator {
        id: toasts
        active: nb.hostPopups
        model: nb.hostPopups ? popups : null
        delegate: NotificationToast {
            id: toast
            required property int index
            required property var model
            qs: nb.qs
            center: nb
            entry: model
            cardWidth: nb.popupWidth
            timeoutMs: {
                const t = model.timeout;
                if (t === -1 || t === undefined) return settings.popupTimeout + (model.urls && model.urls.length > 0 ? 5000 : 0);
                return t;
            }
            onHovered: model.read = true
            onExpired: {
                const hasActions = model.hasDefaultAction || (model.actionLabels || []).length > 0;
                if (model.resident || (hasActions && !model.transient)) model.expired = true;
                else popups.expire(popups.index(index, 0));
            }
            onCloseClicked: popups.close(popups.index(index, 0))
            onDefaultClicked: {
                popups.invokeDefaultAction(popups.index(index, 0), NotificationManager.Notifications.None);
                if (model.resident) model.expired = true; else popups.close(popups.index(index, 0));
            }
            onActionClicked: name => {
                popups.invokeAction(popups.index(index, 0), name, NotificationManager.Notifications.None);
                if (model.resident) model.expired = true; else popups.close(popups.index(index, 0));
            }
            onHeightChanged: Qt.callLater(nb.positionPopups)
            Component.onCompleted: {
                notifId = model.notificationId;
                popups.stopTimeout(popups.index(index, 0));   // we time it ourselves
            }
        }
        onObjectAdded: (index, object) => {
            Qt.callLater(nb.positionPopups);
            try { popups.playSoundHint(popups.index(index, 0)); } catch (e) {}
        }
        onObjectRemoved: (index, object) => {
            // Hand the timeout back to the model (e.g. if a filter change removed it).
            if (object.notifId) popups.startTimeout(object.notifId);
            Qt.callLater(nb.positionPopups);
        }
    }

    // Stack the pop-ups in the screen corner nearest to the widget, or where
    // Plasma's notification settings say.
    function positionPopups() {
        const r = screenRect;
        if (!qs || r.width <= 0 || r.height <= 0) return;
        let pos = settings.popupPosition;   // 0 close to widget, 1 TL, 2 TC, 3 TR, 4 BL, 5 BC, 6 BR
        let top, h;   // h: 0 left, 1 centre, 2 right
        if (pos >= 1 && pos <= 6) {
            top = pos <= 3;
            h = (pos - 1) % 3;
        } else {
            const c = qs.nearestCorner();
            top = c.top;
            h = c.left ? 0 : 2;
        }
        let y = top ? r.y + edge : r.y + r.height - edge;
        for (let i = 0; i < toasts.count; i++) {
            const t = toasts.objectAt(i);
            if (!t) continue;
            const w = t.width;
            t.x = h === 0 ? r.x + edge : h === 1 ? r.x + (r.width - w) / 2 : r.x + r.width - edge - w;
            if (top) { t.y = y; y += t.height + Kirigami.Units.smallSpacing * 2; }
            else { y -= t.height; t.y = y; y -= Kirigami.Units.smallSpacing * 2; }
            // Don't fill more than 80 % of the screen; always show the first one.
            t.visible = i === 0 || (top ? t.y + t.height < r.y + r.height * 0.8 : t.y > r.y + r.height * 0.2);
        }
    }
}
