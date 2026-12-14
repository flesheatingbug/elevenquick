// An on-screen notification pop-up. Created and positioned by NotifBackend.
import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmaCore.Dialog {
    id: toast

    property var qs
    property var center
    property var entry
    property int cardWidth: Kirigami.Units.gridUnit * 20
    property int timeoutMs: 5000
    property var notifId: 0

    signal hovered()
    signal expired()
    signal closeClicked()
    signal defaultClicked()
    signal actionClicked(string name)

    location: PlasmaCore.Types.Floating
    type: PlasmaCore.Dialog.Notification
    flags: Qt.WindowDoesNotAcceptFocus | Qt.WindowStaysOnTopHint
    visible: false

    mainItem: Item {
        width: toast.cardWidth
        height: card.implicitHeight + Kirigami.Units.smallSpacing * 2
        implicitWidth: width
        implicitHeight: height

        // A Dialog only takes Items as children, so the timer lives in here.
        Timer {
            id: timer
            interval: toast.timeoutMs
            running: toast.visible && interval > 0 && !card.hovered
            onTriggered: toast.expired()
        }

        NotificationCard {
            id: card
            anchors { fill: parent; margins: Kirigami.Units.smallSpacing }
            appName: toast.entry ? toast.entry.applicationName || "" : ""
            appIcon: toast.entry ? toast.entry.applicationIconName || "" : ""
            icon: toast.entry ? (toast.entry.image || toast.entry.iconName || "") : ""
            summary: toast.entry ? toast.entry.summary || "" : ""
            body: toast.entry ? toast.entry.body || "" : ""
            actionNames: toast.entry ? toast.entry.actionNames || [] : []
            actionLabels: toast.entry ? toast.entry.actionLabels || [] : []
            closable: true
            onHoveredChanged: if (hovered) toast.hovered()
            onCloseClicked: toast.closeClicked()
            onDefaultClicked: toast.defaultClicked()
            onActionClicked: name => toast.actionClicked(name)
        }

        // Thin bar showing the time left.
        Rectangle {
            id: bar
            visible: timer.interval > 0
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: Kirigami.Units.smallSpacing }
            height: 2
            radius: 1
            color: Kirigami.Theme.highlightColor
            opacity: 0.6
            width: (parent.width - Kirigami.Units.smallSpacing * 2) * progress
            property real progress: 1
            NumberAnimation on progress {
                id: countdown
                from: 1; to: 0
                duration: Math.max(1, timer.interval)
                running: timer.running   // starts over after the mouse leaves, like the timer
            }
        }
    }

}
