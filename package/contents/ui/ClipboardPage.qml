// Clipboard history inside the popup: click an entry to copy it again.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.components as PC3

ColumnLayout {
    id: pg

    property var qs
    readonly property var cfg: Plasmoid.configuration
    readonly property var clip: qs.clip
    readonly property int total: clip ? clip.count : 0

    spacing: Kirigami.Units.smallSpacing

    function pick(uuid) {
        clip.pick(uuid);
        qs.expanded = false;
    }
    function escapeRegExp(s) { return s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"); }

    // Copied files come as addresses with spaces between them; show just the names.
    function fileNames(urls) {
        return urls.trim().split(/\s+/).map(u => {
            const name = u.replace(/\/+$/, "").split("/").pop();
            try { return decodeURIComponent(name); } catch (e) { return name; }
        }).join(", ");
    }

    PageHeader {
        Layout.fillWidth: true
        title: i18n("Clipboard")
        showSwitch: false
        onBack: pg.qs.page = ""
    }

    PC3.TextField {
        id: search
        Layout.fillWidth: true
        visible: pg.total > 0
        placeholderText: i18n("Search…")
        onTextChanged: view.currentIndex = 0
        Keys.onDownPressed: view.incrementCurrentIndex()
        Keys.onUpPressed: view.decrementCurrentIndex()
        onAccepted: if (view.currentItem) pg.pick(view.currentItem.model.uuid)
        Component.onCompleted: forceActiveFocus()
    }

    ListView {
        id: view
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 2
        currentIndex: 0
        highlightMoveDuration: 0
        boundsBehavior: Flickable.StopAtBounds
        model: KItemModels.KSortFilterProxyModel {
            sourceModel: pg.clip ? pg.clip.history : null
            filterRoleName: "display"
            filterRegularExpression: new RegExp(pg.escapeRegExp(search.text), "i")
        }
        QQC2.ScrollBar.vertical: PC3.ScrollBar { policy: view.contentHeight > view.height ? QQC2.ScrollBar.AsNeeded : QQC2.ScrollBar.AlwaysOff }

        delegate: Rectangle {
            id: row
            required property int index
            required property var model
            // Plasma 6.3+: 4 = image, 8 = files. (6.2 has other numbers and no
            // image address; its images show as "▨ 640x480".)
            readonly property bool isImage: model.type === 4 && String(model.decoration || "") !== ""
            readonly property bool isFile: model.type === 8
            readonly property bool hovered: hover.hovered
            // Entries can be megabytes long; only the start is ever visible.
            readonly property string preview: {
                const t = String(model.display || "").slice(0, 400);
                return isFile ? pg.fileNames(t) : t.replace(/\s+/g, " ").trim();
            }

            width: view.width - (view.contentHeight > view.height ? Kirigami.Units.smallSpacing * 3 : 0)
            implicitHeight: Math.max(body.implicitHeight, 32) + Kirigami.Units.smallSpacing * 2
            radius: Math.min(pg.cfg.cornerRadius, 12)
            color: (hovered || (ListView.isCurrentItem && search.activeFocus)) ? pg.qs.tileBgStrong
                 : pg.qs.tileBg
            Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

            HoverHandler { id: hover }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: pg.pick(row.model.uuid)
            }

            RowLayout {
                id: body
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter
                          leftMargin: Kirigami.Units.largeSpacing; rightMargin: Kirigami.Units.smallSpacing }
                spacing: Kirigami.Units.smallSpacing

                Kirigami.Icon {
                    visible: row.isFile
                    source: "document-multiple"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.small
                    Layout.preferredHeight: Kirigami.Units.iconSizes.small
                }
                PC3.Label {
                    visible: !row.isImage
                    Layout.fillWidth: true
                    text: row.preview
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
                Image {
                    visible: row.isImage
                    Layout.fillWidth: true
                    Layout.preferredHeight: Kirigami.Units.gridUnit * 4
                    source: row.isImage ? row.model.decoration : ""
                    sourceSize.height: Kirigami.Units.gridUnit * 8
                    asynchronous: true
                    cache: false
                    fillMode: Image.PreserveAspectFit
                    horizontalAlignment: Image.AlignLeft
                }
                IconButton {
                    opacity: row.hovered ? 1 : 0
                    enabled: row.hovered   // no accidental deletes on a touch screen
                    iconName: "edit-delete"
                    tip: i18n("Remove from history")
                    onClicked: pg.clip.remove(row.model.uuid)
                }
            }
        }

        PC3.Label {
            anchors.centerIn: parent
            width: parent.width
            visible: view.count === 0
            horizontalAlignment: Text.AlignHCenter
            opacity: 0.7
            text: pg.total > 0 ? i18n("No matches") : i18n("Nothing copied yet")
        }
    }

    RowLayout {
        Layout.fillWidth: true
        PC3.ToolButton {
            icon.name: "edit-clear-history"
            text: i18n("Clear all")
            enabled: pg.total > 0
            onClicked: { const c = pg.clip; pg.qs.expanded = false; c.clear(); }
        }
        Item { Layout.fillWidth: true }
        PC3.ToolButton {
            icon.name: "configure"
            text: i18n("Clipboard settings")
            onClicked: { const c = pg.clip; pg.qs.expanded = false; c.configure(); }
        }
    }
}
