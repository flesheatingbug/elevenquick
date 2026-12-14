// Opened by clicking the clock: notifications (if placed here) and a calendar.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

PlasmaCore.Dialog {
    id: dlg

    property var qs
    property date now: new Date()
    readonly property bool showNotifs: qs.notifInClock

    location: Plasmoid.location
    type: PlasmaCore.Dialog.PopupMenu
    flags: Qt.WindowStaysOnTopHint
    hideOnWindowDeactivate: true

    onVisibleChanged: {
        if (visible) { calendar.today = new Date(); calendar.goToday(); }
        else if (showNotifs && qs.notif) qs.notif.markAllRead();
    }

    mainItem: Item {
        readonly property int pad: Kirigami.Units.smallSpacing * 2
        implicitWidth: Math.max(col.implicitWidth, Kirigami.Units.gridUnit * 20) + pad * 2
        implicitHeight: col.implicitHeight + pad * 2
        width: implicitWidth
        height: implicitHeight

        ColumnLayout {
            id: col
            anchors { fill: parent; margins: parent.pad }
            spacing: Kirigami.Units.largeSpacing

            NotificationList {
                Layout.fillWidth: true
                visible: dlg.showNotifs
                qs: dlg.qs
                maxHeight: Kirigami.Units.gridUnit * 20
                onDone: dlg.visible = false
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                visible: dlg.showNotifs
                color: Kirigami.Theme.textColor
                opacity: 0.1
            }

            // Today, in full
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.smallSpacing
                spacing: 0
                PC3.Label {
                    text: Qt.locale().toString(dlg.now, "dddd")
                    opacity: 0.7
                }
                PC3.Label {
                    text: Qt.locale().toString(dlg.now, Qt.locale().dateFormat(Locale.LongFormat)
                                                   .replace(/^\s*dddd[,\s]*/, ""))
                    font.weight: Font.DemiBold
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.35
                }
            }

            CalendarView {
                id: calendar
                Layout.fillWidth: true
                qs: dlg.qs
            }
        }
    }
}
