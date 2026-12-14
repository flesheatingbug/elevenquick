// Notification history: header with Do Not Disturb and Clear all, then the list.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

ColumnLayout {
    id: list

    property var qs
    property int maxHeight: Kirigami.Units.gridUnit * 18
    signal done()   // something was opened; the caller may close its popup

    readonly property var cfg: Plasmoid.configuration
    readonly property var nb: qs.notif
    readonly property int count: nb ? nb.count : 0

    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        PC3.Label {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            text: list.count > 0 ? i18n("Notifications (%1)", list.count) : i18n("Notifications")
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        IconButton {
            visible: list.nb !== null
            iconName: list.nb && list.nb.active ? "notifications-disabled" : "notifications"
            tip: list.nb && list.nb.active ? i18n("Turn off Do not disturb") : i18n("Do not disturb")
            onClicked: list.nb.toggle()
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: "transparent"
                border.width: 1
                border.color: list.qs.accent
                visible: list.nb && list.nb.active
            }
        }
        PC3.ToolButton {
            visible: list.count > 0
            text: i18n("Clear all")
            onClicked: list.nb.clearAll()
        }
    }

    // Empty / unavailable states
    ColumnLayout {
        Layout.fillWidth: true
        visible: list.count === 0
        spacing: Kirigami.Units.smallSpacing
        Layout.topMargin: Kirigami.Units.smallSpacing
        Layout.bottomMargin: Kirigami.Units.largeSpacing
        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            source: list.nb && list.nb.active ? "notifications-disabled" : "notifications"
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            opacity: 0.4
        }
        PC3.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            opacity: 0.6
            text: !list.nb ? i18n("Notifications aren't available on this system.")
                : !list.nb.serverValid ? (list.nb.serverOwner
                    ? i18n("%1 is handling notifications.", list.nb.serverOwner)
                    : i18n("Another app is handling notifications."))
                : list.nb.active ? i18n("Do not disturb is on")
                : i18n("No new notifications")
        }
    }

    ListView {
        id: view
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, list.maxHeight)
        visible: list.count > 0
        clip: true
        spacing: Kirigami.Units.smallSpacing
        boundsBehavior: Flickable.StopAtBounds
        model: list.nb ? list.nb.history : null
        QQC2.ScrollBar.vertical: PC3.ScrollBar { policy: view.contentHeight > view.height ? QQC2.ScrollBar.AsNeeded : QQC2.ScrollBar.AlwaysOff }

        delegate: Rectangle {
            id: row
            required property int index
            required property var model
            readonly property bool canAct: !model.expired || model.resident

            width: view.width - (view.contentHeight > view.height ? Kirigami.Units.smallSpacing * 3 : 0)
            implicitHeight: card.implicitHeight + Kirigami.Units.largeSpacing * 1.5
            radius: Math.min(list.cfg.cornerRadius, Kirigami.Units.gridUnit)
            color: card.hovered ? list.qs.tileBgStrong : list.qs.tileBg
            border.width: list.cfg.showBorders ? 1 : 0
            border.color: list.qs.tileBorder
            Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

            NotificationCard {
                id: card
                anchors { left: parent.left; right: parent.right; top: parent.top
                          margins: Kirigami.Units.largeSpacing * 0.75 }
                appName: row.model.applicationName || ""
                appIcon: row.model.applicationIconName || ""
                icon: row.model.image || row.model.iconName || ""
                summary: row.model.summary || ""
                body: row.model.body || ""
                time: list.nb.ago(isNaN(row.model.updated) ? row.model.created : row.model.updated)
                actionNames: row.model.actionNames || []
                actionLabels: row.model.actionLabels || []
                showActions: row.canAct
                closable: !!row.model.closable
                configurable: !!row.model.configurable
                clickable: row.canAct && !!row.model.hasDefaultAction
                unread: !row.model.read && list.nb.history.lastRead < row.model.created
                maxBodyLines: 3
                onCloseClicked: list.nb.close(row.index)
                onDefaultClicked: { list.nb.activate(row.index, row.model.resident); list.done(); }
                onActionClicked: name => { list.nb.invoke(row.index, name, row.model.resident); list.done(); }
                onConfigureClicked: { list.nb.configure(row.index); list.done(); }
            }
        }

        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Kirigami.Units.longDuration } }
        remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Kirigami.Units.shortDuration } }
        displaced: Transition { NumberAnimation { property: "y"; duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic } }
    }
}
