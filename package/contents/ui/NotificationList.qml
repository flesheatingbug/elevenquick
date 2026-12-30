// Notification history: header with Do Not Disturb and Clear all, then the list.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

ColumnLayout {
    id: list

    property var qs
    property int maxHeight: Kirigami.Units.gridUnit * 18
    signal done()   // something was opened; the caller may close its popup

    readonly property var dnd: qs.notif            // Do not disturb
    readonly property bool dndOn: !!dnd && dnd.active
    readonly property var host: qs.notifHost       // history; null without the module
    readonly property int count: view.count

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
            visible: list.dnd !== null
            iconName: list.dndOn ? "notifications-disabled" : "notifications"
            tip: list.dndOn ? i18n("Turn off Do not disturb") : i18n("Do not disturb")
            onClicked: list.dnd.toggle()
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: "transparent"
                border.width: 1
                border.color: list.qs.accent
                visible: list.dndOn
            }
        }
        PC3.ToolButton {
            visible: list.count > 0
            text: i18n("Clear all")
            onClicked: list.host.clearHistory()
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
            source: list.dndOn ? "notifications-disabled" : "notifications"
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            opacity: 0.4
        }
        PC3.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            opacity: 0.6
            text: !list.host ? i18n("Notifications aren't available on this system.")
                : !list.host.serverValid ? (list.host.serverOwner
                    ? i18n("%1 is handling notifications.", list.host.serverOwner)
                    : i18n("Another app is handling notifications."))
                : list.dndOn ? i18n("Do not disturb is on")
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
        model: list.host ? list.host.historyModel : null
        QQC2.ScrollBar.vertical: PC3.ScrollBar { policy: view.contentHeight > view.height ? QQC2.ScrollBar.AsNeeded : QQC2.ScrollBar.AlwaysOff }

        delegate: NotifRow {
            qs: list.qs
            width: view.width - (view.contentHeight > view.height ? Kirigami.Units.smallSpacing * 3 : 0)
            onDone: list.done()
        }

        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Kirigami.Units.longDuration } }
        remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Kirigami.Units.shortDuration } }
        displaced: Transition { NumberAnimation { property: "y"; duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic } }
    }
}
