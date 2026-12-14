// One notification: app name, time, icon, summary, body and action buttons.
// Used by the notification list and by the on-screen pop-ups.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

Item {
    id: card

    property string appName
    property var appIcon
    property var icon          // notification image (QImage) or icon name
    property string summary
    property string body
    property string time
    property var actionNames: []
    property var actionLabels: []
    property bool showActions: true
    property bool closable: true
    property bool configurable: false
    property bool clickable: true
    property bool unread: false
    property int maxBodyLines: 4

    signal closeClicked()
    signal defaultClicked()
    signal actionClicked(string name)
    signal configureClicked()

    readonly property bool hovered: hover.hovered
    readonly property bool hasBigIcon: !!icon && String(icon) !== "" && String(icon) !== String(appIcon)

    implicitHeight: col.implicitHeight

    HoverHandler { id: hover }
    TapHandler {
        enabled: card.clickable
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onTapped: (pt, button) => {
            if (button === Qt.MiddleButton) { if (card.closable) card.closeClicked(); }
            else card.defaultClicked();
        }
    }

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top }
        spacing: Kirigami.Units.smallSpacing

        // App row
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing
            Rectangle {
                visible: card.unread
                Layout.preferredWidth: 6
                Layout.preferredHeight: 6
                radius: 3
                color: Kirigami.Theme.highlightColor
            }
            Kirigami.Icon {
                source: card.appIcon || "preferences-desktop-notification"
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            PC3.Label {
                Layout.fillWidth: true
                text: card.appName
                elide: Text.ElideRight
                font: Kirigami.Theme.smallFont
                opacity: 0.75
            }
            PC3.Label {
                text: card.time
                font: Kirigami.Theme.smallFont
                opacity: 0.6
                visible: text !== ""
            }
            IconButton {
                visible: card.configurable && card.hovered
                size: 22
                iconName: "configure"
                tip: i18n("Notification settings for this app")
                onClicked: card.configureClicked()
            }
            IconButton {
                visible: card.closable
                opacity: card.hovered ? 1 : 0.6
                size: 22
                iconName: "window-close"
                tip: i18n("Close")
                onClicked: card.closeClicked()
            }
        }

        // Content
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.largeSpacing
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 2
                PC3.Label {
                    Layout.fillWidth: true
                    text: card.summary
                    visible: text !== ""
                    font.weight: Font.DemiBold
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
                PC3.Label {
                    Layout.fillWidth: true
                    text: card.body
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    maximumLineCount: card.maxBodyLines
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    opacity: 0.85
                    onLinkActivated: link => Qt.openUrlExternally(link)
                }
            }
            Kirigami.Icon {
                visible: card.hasBigIcon
                source: card.hasBigIcon ? card.icon : ""
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: Kirigami.Units.iconSizes.large
                Layout.preferredHeight: Kirigami.Units.iconSizes.large
            }
        }

        // Actions
        Flow {
            Layout.fillWidth: true
            visible: card.showActions && card.actionLabels && card.actionLabels.length > 0
            spacing: Kirigami.Units.smallSpacing
            Repeater {
                model: card.showActions ? card.actionLabels : []
                delegate: PC3.Button {
                    required property int index
                    required property string modelData
                    text: modelData
                    onClicked: card.actionClicked(card.actionNames[index])
                }
            }
        }
    }
}
