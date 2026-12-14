import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_clockEnabled: clockEnabled.checked
    property alias cfg_clockPosition: clockPosition.currentIndex
    property alias cfg_clockTimeFormat: clockTimeFormat.currentIndex
    property alias cfg_clockCustomTime: clockCustomTime.text
    property alias cfg_clockShowSeconds: clockShowSeconds.checked
    property alias cfg_clockShowDate: clockShowDate.checked
    property alias cfg_clockDateFormat: clockDateFormat.currentIndex
    property alias cfg_clockCustomDate: clockCustomDate.text
    property alias cfg_clockStacked: clockStacked.checked
    property alias cfg_clockAlign: clockAlign.currentIndex
    property alias cfg_clockFontSize: clockFontSize.value
    property alias cfg_clockBold: clockBold.checked
    property alias cfg_calendarWeekNumbers: calendarWeekNumbers.checked
    property alias cfg_calendarFirstDay: calendarFirstDay.currentIndex
    property alias cfg_notifEnabled: notifEnabled.checked
    property alias cfg_notifPlace: notifPlace.currentIndex
    property alias cfg_notifPopups: notifPopups.currentIndex
    property alias cfg_notifBadge: notifBadge.checked

    // Live preview of the formats picked below.
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: page.now = new Date() }
    readonly property string previewTime: {
        const sec = clockShowSeconds.checked;
        let f;
        switch (clockTimeFormat.currentIndex) {
        case 1: f = sec ? "HH:mm:ss" : "HH:mm"; break;
        case 2: f = sec ? "h:mm:ss AP" : "h:mm AP"; break;
        case 3: f = clockCustomTime.text || "HH:mm"; break;
        default:
            f = Qt.locale().timeFormat(Locale.ShortFormat);
            if (sec && f.indexOf("s") < 0) f = f.replace(/(mm)/, "$1:ss");
            if (!sec) f = f.replace(/[:.]ss/, "");
            f = f.replace(/\s*t+\s*/g, " ").trim();
        }
        return Qt.locale().toString(now, f);
    }
    readonly property string previewDate: {
        const fs = [Qt.locale().dateFormat(Locale.ShortFormat), "ddd d MMM", Qt.locale().dateFormat(Locale.LongFormat),
                    "yyyy-MM-dd", clockCustomDate.text || "ddd d MMM"];
        return Qt.locale().toString(now, fs[clockDateFormat.currentIndex] || fs[0]);
    }

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Clock") }

        QQC2.CheckBox {
            id: clockEnabled
            Kirigami.FormData.label: i18n("Clock:")
            text: i18n("Show a clock in the panel (click it for the calendar)")
        }
        QQC2.Label {
            enabled: clockEnabled.checked
            Kirigami.FormData.label: i18n("Preview:")
            text: page.previewTime + (clockShowDate.checked ? "   " + page.previewDate : "")
            font.weight: Font.DemiBold
        }
        QQC2.ComboBox {
            id: clockPosition
            enabled: clockEnabled.checked
            Kirigami.FormData.label: i18n("Position:")
            model: [i18n("After the quick settings icons"), i18n("Before the tray icons")]
        }
        QQC2.ComboBox {
            id: clockTimeFormat
            enabled: clockEnabled.checked
            Kirigami.FormData.label: i18n("Time format:")
            model: [i18n("System default"), i18n("24-hour"), i18n("12-hour"), i18n("Custom")]
        }
        QQC2.TextField {
            id: clockCustomTime
            visible: clockTimeFormat.currentIndex === 3
            enabled: clockEnabled.checked
            Kirigami.FormData.label: i18n("Custom time:")
            placeholderText: "HH:mm"
        }
        QQC2.CheckBox {
            id: clockShowSeconds
            enabled: clockEnabled.checked && clockTimeFormat.currentIndex !== 3
            text: i18n("Show seconds")
        }
        QQC2.CheckBox {
            id: clockShowDate
            enabled: clockEnabled.checked
            Kirigami.FormData.label: i18n("Date:")
            text: i18n("Show the date")
        }
        QQC2.ComboBox {
            id: clockDateFormat
            enabled: clockEnabled.checked && clockShowDate.checked
            Kirigami.FormData.label: i18n("Date format:")
            model: [i18n("Short (system default)"), i18n("Weekday, day and month"), i18n("Long (system default)"),
                    i18n("ISO (2026-12-14)"), i18n("Custom")]
        }
        QQC2.TextField {
            id: clockCustomDate
            visible: clockDateFormat.currentIndex === 4
            enabled: clockEnabled.checked && clockShowDate.checked
            Kirigami.FormData.label: i18n("Custom date:")
            placeholderText: "ddd d MMM"
        }
        QQC2.Label {
            visible: clockCustomTime.visible || clockCustomDate.visible
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: i18n("Codes: H/HH hour (24h), h/hh hour (12h), mm minutes, ss seconds, AP AM/PM, d/dd day, ddd/dddd weekday, M/MM/MMM/MMMM month, yy/yyyy year. Put other text in 'single quotes'.")
        }
        QQC2.CheckBox {
            id: clockStacked
            enabled: clockEnabled.checked && clockShowDate.checked
            Kirigami.FormData.label: i18n("Layout:")
            text: i18n("Date under the time when the panel is tall enough")
        }
        QQC2.ComboBox {
            id: clockAlign
            enabled: clockEnabled.checked && clockShowDate.checked && clockStacked.checked
            Kirigami.FormData.label: i18n("Align:")
            model: [i18n("Centre"), i18n("Left"), i18n("Right")]
        }
        RowLayout {
            enabled: clockEnabled.checked
            Kirigami.FormData.label: i18n("Text size:")
            QQC2.SpinBox {
                id: clockFontSize
                from: 0; to: 32
                textFromValue: v => v === 0 ? i18n("Auto") : i18n("%1 pt", v)
                valueFromText: t => parseInt(t) || 0
            }
            QQC2.CheckBox { id: clockBold; text: i18n("Bold") }
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Calendar") }

        QQC2.ComboBox {
            id: calendarFirstDay
            Kirigami.FormData.label: i18n("First day of week:")
            model: [i18n("System default"), Qt.locale().dayName(1), Qt.locale().dayName(2), Qt.locale().dayName(3),
                    Qt.locale().dayName(4), Qt.locale().dayName(5), Qt.locale().dayName(6), Qt.locale().dayName(0)]
        }
        QQC2.CheckBox {
            id: calendarWeekNumbers
            text: i18n("Show week numbers")
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: i18n("Notifications") }

        QQC2.CheckBox {
            id: notifEnabled
            Kirigami.FormData.label: i18n("Notifications:")
            text: i18n("Show your notifications in this widget")
        }
        QQC2.ComboBox {
            id: notifPlace
            enabled: notifEnabled.checked
            Kirigami.FormData.label: i18n("Show them in:")
            model: [i18n("The clock's popup (quick settings if no clock)"), i18n("The quick settings popup")]
        }
        QQC2.CheckBox {
            id: notifBadge
            enabled: notifEnabled.checked
            text: i18n("Show the unread count in the panel")
        }
        QQC2.ComboBox {
            id: notifPopups
            Kirigami.FormData.label: i18n("Pop-ups:")
            model: [i18n("Automatic"), i18n("Always show them from this widget"), i18n("Never")]
        }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            text: i18n("Automatic shows pop-ups from this widget only when Plasma's own Notifications widget isn't in a panel or system tray, so you can remove it without losing pop-ups and never get two of each. Timeouts, position, Do not disturb and per-app rules still come from System Settings > Notifications.")
        }
    }
}
