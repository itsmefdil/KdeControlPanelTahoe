import QtQuick
import org.kde.plasma.plasma5support as P5Support

// Run a shell command and get its result in a callback:
//   exec.run("kreadconfig6 ...", (code, stdout, stderr) => { ... })
// Commands run through a shell, so always pass arguments through quote().
P5Support.DataSource {
    id: ds

    engine: "executable"
    connectedSources: []

    property var callbacks: ({})

    function quote(arg) {
        return "'" + String(arg).replace(/'/g, "'\\''") + "'";
    }

    function run(cmd, callback) {
        if (callback) {
            callbacks[cmd] = callback;
        }
        connectSource(cmd);
    }

    onNewData: (source, data) => {
        const cb = callbacks[source];
        delete callbacks[source];
        disconnectSource(source);
        if (cb) {
            cb(data["exit code"], (data.stdout || "").trim(), (data.stderr || "").trim());
        }
    }
}
