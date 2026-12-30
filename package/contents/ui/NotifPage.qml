// Notification history sub-page, with the Do not disturb switch on top.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

ColumnLayout {
    id: pg

    property var qs
    readonly property var host: qs.notifHost
    readonly property var hm: host.historyModel

    spacing: Kirigami.Units.smallSpacing

    // Everything seen once the page is left.
    Component.onDestruction: if (pg.host) pg.host.markAllRead()

    PageHeader {
        Layout.fillWidth: true
        title: i18n("Notifications")
        checked: pg.qs.tileInfo("dnd").active
        onBack: pg.qs.page = ""
        onToggled: pg.qs.toggleTile("dnd")
    }
    PC3.Label {
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.smallSpacing
        visible: pg.qs.tileInfo("dnd").active
        text: i18n("Do not disturb is on: new notifications only go to this list.")
        wrapMode: Text.Wrap
        font: Kirigami.Theme.smallFont
        opacity: 0.7
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        QQC2.ScrollView {
            anchors.fill: parent
            QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

            ListView {
                id: list
                clip: true
                model: pg.hm
                spacing: Kirigami.Units.smallSpacing
                boundsBehavior: Flickable.StopAtBounds

                delegate: NotifRow {
                    qs: pg.qs
                    onDone: pg.qs.expanded = false
                }
            }
        }

        Kirigami.PlaceholderMessage {
            anchors.centerIn: parent
            width: parent.width - Kirigami.Units.gridUnit * 2
            visible: list.count === 0
            icon.name: "preferences-desktop-notification-bell"
            text: i18n("No notifications")
        }
    }

    RowLayout {
        Layout.fillWidth: true
        PC3.ToolButton {
            icon.name: "configure"
            text: i18n("Settings")
            onClicked: pg.qs.openSettings("kcm_notifications")
        }
        Item { Layout.fillWidth: true }
        PC3.ToolButton {
            enabled: list.count > 0
            icon.name: "edit-clear-history"
            text: i18n("Clear all")
            onClicked: pg.host.clearHistory()
        }
    }
}
