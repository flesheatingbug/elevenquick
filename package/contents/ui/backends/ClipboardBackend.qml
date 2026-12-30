// Clipboard history. This is Plasma's own (Klipper), shared with its Clipboard
// widget and Meta+V, so all of them show the same list.
// Needs Plasma 6.2+. Loaded through a Loader, and only while the Clipboard tile
// is on: creating it is what makes Plasma record the history.
import QtQuick
import org.kde.plasma.private.clipboard as Private

Item {
    id: cb

    // Keeps Klipper running even when Plasma's Clipboard widget isn't in use.
    Private.KlipperInterface { id: klipper }
    Private.HistoryModel { id: historyModel }

    readonly property var history: historyModel
    readonly property int count: historyModel.count

    function pick(uuid) { historyModel.moveToTop(uuid); }   // the top item is what gets pasted
    function remove(uuid) { historyModel.remove(uuid); }
    function clear() { historyModel.clearHistory(); }       // Plasma asks first
    function configure() { klipper.configure(); }
}
