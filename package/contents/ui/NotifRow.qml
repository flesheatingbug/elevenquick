// One row of the notification history: the card, its background and what
// clicking it does. Used by NotificationList and NotifPage.
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

Rectangle {
    id: row

    property var qs
    signal done()    // something was opened: the popup may close

    required property var model
    required property int index
    readonly property var host: qs.notifHost
    readonly property var hm: host.historyModel
    readonly property bool canOpen: !!model.hasDefaultAction

    width: ListView.view.width
    implicitHeight: card.implicitHeight + Kirigami.Units.smallSpacing * 3
    radius: Math.min(Plasmoid.configuration.cornerRadius, 12)
    color: hover.hovered && canOpen ? qs.tileBgStrong : qs.tileBg
    border.width: Plasmoid.configuration.showBorders ? 1 : 0
    border.color: qs.tileBorder

    function idx() { return hm.index(index, 0); }
    function close() {
        if (card.jobRunning) model.dismissed = true;
        else hm.close(idx());
    }

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: row.canOpen ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                if (row.model.closable) row.close();
            } else if (row.canOpen) {
                // The row may be gone after the action.
                const finished = row.done;
                row.hm.invokeDefaultAction(row.idx(), row.host.behavior(!!row.model.resident));
                finished();
            }
        }
    }
    NotifCard {
        id: card
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: Kirigami.Units.smallSpacing * 1.5 }
        host: row.host
        m: row.model
        hovered: hover.hovered
        unread: !row.model.read && row.hm.lastRead < row.model.created
        onCloseClicked: row.close()
        onConfigureClicked: { row.hm.configure(row.idx()); row.done(); }
        onActionClicked: name => {
            const i = row.idx();
            if (name === "__suspend") row.hm.suspendJob(i);
            else if (name === "__resume") row.hm.resumeJob(i);
            else if (name === "__kill") row.hm.killJob(i);
            else {
                const finished = row.done;
                row.hm.invokeAction(i, name, row.host.behavior(!!row.model.resident));
                finished();
            }
        }
    }
}
