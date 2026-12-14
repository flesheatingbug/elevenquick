// Month calendar: month header with arrows, weekday names, day grid and
// optional week numbers. Scroll to change month, click the title for today.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

ColumnLayout {
    id: cal

    property var qs
    property date today: new Date()
    readonly property var cfg: Plasmoid.configuration
    readonly property var loc: Qt.locale()

    // Month on show
    property int year: today.getFullYear()
    property int month: today.getMonth()
    property date selected: today

    // Qt.locale().firstDayOfWeek: 0 = Sunday … 6 = Saturday. Config: 0 = locale, 1 = Mon … 7 = Sun.
    readonly property int firstDay: cfg.calendarFirstDay > 0 ? cfg.calendarFirstDay % 7 : loc.firstDayOfWeek
    readonly property bool weekNumbers: cfg.calendarWeekNumbers
    readonly property int cell: Kirigami.Units.gridUnit * 2

    spacing: Kirigami.Units.smallSpacing

    function goToday() { year = today.getFullYear(); month = today.getMonth(); selected = today; }
    function shift(n) {
        const d = new Date(year, month + n, 1);
        year = d.getFullYear(); month = d.getMonth();
    }
    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }
    // ISO 8601 week number
    function isoWeek(d) {
        const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        const day = t.getUTCDay() || 7;
        t.setUTCDate(t.getUTCDate() + 4 - day);
        const y0 = new Date(Date.UTC(t.getUTCFullYear(), 0, 1));
        return Math.ceil(((t - y0) / 86400000 + 1) / 7);
    }
    // 42 dates starting at the first column of the week holding the 1st.
    readonly property var days: {
        const first = new Date(year, month, 1);
        const back = (first.getDay() - firstDay + 7) % 7;
        const out = [];
        for (let i = 0; i < 42; i++) out.push(new Date(year, month, 1 - back + i));
        return out;
    }

    // ---- Header -----------------------------------------------------------
    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        PC3.Label {
            id: title
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            text: cal.loc.standaloneMonthName(cal.month, Locale.LongFormat) + " " + cal.year
            font.weight: Font.DemiBold
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1
            color: titleMa.containsMouse ? cal.qs.accent : Kirigami.Theme.textColor
            MouseArea {
                id: titleMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: cal.goToday()
            }
        }
        IconButton { iconName: "go-up"; tip: i18n("Previous month"); onClicked: cal.shift(-1) }
        IconButton { iconName: "go-down"; tip: i18n("Next month"); onClicked: cal.shift(1) }
    }

    // ---- Grid -------------------------------------------------------------
    GridLayout {
        id: grid
        Layout.alignment: Qt.AlignHCenter
        columns: cal.weekNumbers ? 8 : 7
        rowSpacing: 2
        columnSpacing: 2

        // Weekday names
        Item { visible: cal.weekNumbers; Layout.preferredWidth: cal.cell; Layout.preferredHeight: cal.cell * 0.8 }
        Repeater {
            model: 7
            delegate: PC3.Label {
                required property int index
                Layout.preferredWidth: cal.cell
                Layout.preferredHeight: cal.cell * 0.8
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: cal.loc.dayName((cal.firstDay + index) % 7, Locale.ShortFormat).slice(0, 2)
                font: Kirigami.Theme.smallFont
                opacity: 0.6
            }
        }

        Repeater {
            model: cal.weekNumbers ? 48 : 42
            delegate: Item {
                id: cellItem
                required property int index
                readonly property bool isWeek: cal.weekNumbers && index % 8 === 0
                readonly property int dayIndex: cal.weekNumbers ? index - Math.floor(index / 8) - 1 : index
                readonly property date date: cal.days[isWeek ? Math.min(41, dayIndex + 1) : dayIndex]
                readonly property bool inMonth: date.getMonth() === cal.month
                readonly property bool isToday: !isWeek && cal.sameDay(date, cal.today)
                readonly property bool isSelected: !isWeek && !isToday && cal.sameDay(date, cal.selected)

                Layout.preferredWidth: cal.cell
                Layout.preferredHeight: cal.cell

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height) - 2
                    height: width
                    radius: width / 2
                    visible: !cellItem.isWeek
                    color: cellItem.isToday ? cal.qs.accent
                         : dayMa.containsMouse ? cal.qs.tileBgStrong : "transparent"
                    border.width: cellItem.isSelected ? 1 : 0
                    border.color: cal.qs.accent
                }
                PC3.Label {
                    anchors.centerIn: parent
                    // Week numbers use the middle of the row so Sunday-first weeks still match ISO.
                    text: cellItem.isWeek
                          ? cal.isoWeek(new Date(cellItem.date.getFullYear(), cellItem.date.getMonth(), cellItem.date.getDate() + 3))
                          : cellItem.date.getDate()
                    font: cellItem.isWeek ? Kirigami.Theme.smallFont : Kirigami.Theme.defaultFont
                    color: cellItem.isToday ? cal.qs.onAccent : Kirigami.Theme.textColor
                    opacity: cellItem.isWeek ? 0.45 : cellItem.inMonth ? 1 : 0.4
                }
                MouseArea {
                    id: dayMa
                    anchors.fill: parent
                    enabled: !cellItem.isWeek
                    hoverEnabled: true
                    onClicked: {
                        cal.selected = cellItem.date;
                        if (!cellItem.inMonth) { cal.year = cellItem.date.getFullYear(); cal.month = cellItem.date.getMonth(); }
                    }
                }
            }
        }
    }

    WheelHandler {
        target: null
        onWheel: ev => { if (ev.angleDelta.y !== 0) cal.shift(ev.angleDelta.y > 0 ? -1 : 1); }
    }
}
