// Panel clock. Click for the calendar (and notifications, if placed there).
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

MouseArea {
    id: clock

    property var qs
    property bool vertical: false
    property int thickness: 30

    readonly property var cfg: Plasmoid.configuration
    readonly property string timeText: qs.clockTime
    readonly property string dateText: cfg.clockShowDate ? qs.clockDate : ""
    // Two lines when the panel is tall enough (or when vertical, where width is tight).
    readonly property bool stacked: dateText !== "" && (vertical || (cfg.clockStacked && thickness >= Kirigami.Units.gridUnit * 1.9))
    readonly property real autoPx: stacked ? Math.max(9, Math.min(thickness * 0.34, Kirigami.Units.gridUnit * 0.85))
                                           : Math.max(9, Math.min(thickness * 0.5, Kirigami.Units.gridUnit * 0.85))
    readonly property int badge: cfg.notifEnabled && cfg.notifBadge && qs.notif ? qs.notif.unread : 0
    readonly property bool dnd: cfg.notifEnabled && qs.notif ? qs.notif.active : false

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    implicitWidth: vertical ? thickness : row.implicitWidth + Kirigami.Units.smallSpacing * 4
    implicitHeight: vertical ? row.implicitHeight + Kirigami.Units.smallSpacing * 3 : thickness

    property bool wasOpen: false
    onPressed: wasOpen = popup.visible
    onClicked: popup.visible = !wasOpen

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: 6
        color: Kirigami.Theme.textColor
        opacity: popup.visible ? 0.14 : clock.containsMouse ? 0.08 : 0
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }

    GridLayout {
        id: row
        anchors.centerIn: parent
        flow: clock.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rowSpacing: 2
        columnSpacing: Kirigami.Units.smallSpacing * 1.5

        ColumnLayout {
            spacing: 0
            Layout.alignment: Qt.AlignCenter
            PC3.Label {
                Layout.alignment: clock.cfg.clockAlign === 1 ? Qt.AlignLeft : clock.cfg.clockAlign === 2 ? Qt.AlignRight : Qt.AlignHCenter
                text: clock.stacked || clock.dateText === "" ? clock.timeText : clock.timeText + "   " + clock.dateText
                font.pixelSize: clock.cfg.clockFontSize > 0 ? clock.cfg.clockFontSize * 1.333 : clock.autoPx
                font.weight: clock.cfg.clockBold ? Font.DemiBold : Font.Normal
                font.features: { "tnum": 1 }
                wrapMode: clock.vertical ? Text.Wrap : Text.NoWrap
                horizontalAlignment: Text.AlignHCenter
                Layout.maximumWidth: clock.vertical ? clock.thickness - 4 : -1
            }
            PC3.Label {
                visible: clock.stacked
                Layout.alignment: clock.cfg.clockAlign === 1 ? Qt.AlignLeft : clock.cfg.clockAlign === 2 ? Qt.AlignRight : Qt.AlignHCenter
                text: clock.dateText
                font.pixelSize: clock.cfg.clockFontSize > 0 ? clock.cfg.clockFontSize * 1.333 : clock.autoPx
                font.features: { "tnum": 1 }
                wrapMode: clock.vertical ? Text.Wrap : Text.NoWrap
                horizontalAlignment: Text.AlignHCenter
                Layout.maximumWidth: clock.vertical ? clock.thickness - 4 : -1
                opacity: 0.85
            }
        }

        // Unread count / Do not disturb
        Item {
            visible: clock.badge > 0 || clock.dnd
            Layout.alignment: Qt.AlignCenter
            implicitWidth: clock.dnd && clock.badge === 0 ? Kirigami.Units.iconSizes.small : Math.max(bubble.height, num.implicitWidth + 8)
            implicitHeight: Kirigami.Units.iconSizes.small
            Kirigami.Icon {
                anchors.fill: parent
                visible: clock.dnd && clock.badge === 0
                source: "notifications-disabled"
            }
            Rectangle {
                id: bubble
                visible: clock.badge > 0
                anchors.centerIn: parent
                height: Math.round(Kirigami.Units.iconSizes.small * 1.05)
                width: parent.implicitWidth
                radius: height / 2
                color: clock.dnd ? Kirigami.Theme.disabledTextColor : clock.qs.accent
                PC3.Label {
                    id: num
                    anchors.centerIn: parent
                    text: clock.badge > 99 ? "99+" : clock.badge
                    color: clock.qs.onAccent
                    font.pixelSize: parent.height * 0.62
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    QQC2.ToolTip.visible: containsMouse && !popup.visible
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
    QQC2.ToolTip.text: Qt.locale().toString(qs.now, Qt.locale().dateFormat(Locale.LongFormat))
                       + (badge > 0 ? "\n" + i18np("%1 unread notification", "%1 unread notifications", badge) : "")

    ClockPopup {
        id: popup
        visualParent: clock
        qs: clock.qs
        now: clock.qs.now
    }
}
