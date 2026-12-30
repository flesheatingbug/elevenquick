// Runs a shell command without blocking the UI. The callback receives
// (stdout, exitCode). Every call runs, also when the same command is still
// running. Destroying an Exec drops its pending callbacks.
//
// Command names must repeat. Every DataSource in Plasma keeps a property for
// each source name it has ever seen, never drops one, and rebuilds the whole
// set for each new name: with a counter in the name, the panel got slower with
// every command. So a name is used again once Plasma has let go of it.
import QtQuick
import org.kde.plasma.plasma5support as P5Support
import "../lib/util.js" as U

QtObject {
    id: exec

    // Keeps two Execs (say, on two panels) from sharing one run. Numbers are
    // handed out again too: pages that open and close make a new Exec each time.
    property int tag: -1
    Component.onDestruction: if (tag >= 0) U.freeTag(tag)

    readonly property P5Support.DataSource source: P5Support.DataSource {
        id: source

        property var callbacks: ({})
        property var used: ({})      // names Plasma still holds

        engine: "executable"
        connectedSources: []

        onNewData: (name, data) => {
            if (!(name in callbacks) || data["exit code"] === undefined)
                return;
            const cb = callbacks[name];
            delete callbacks[name];
            disconnectSource(name);
            if (cb)
                cb(data["stdout"] || "", data["exit code"]);
        }
        onSourceRemoved: name => { delete used[name]; }
    }

    function run(cmd, cb) {
        if (tag < 0)
            tag = U.takeTag();
        let slot = 0, name;
        do {
            name = cmd + " #" + tag + "." + slot++;
        } while (source.used[name]);
        source.used[name] = true;
        source.callbacks[name] = cb || null;
        source.connectSource(name);
    }
}
