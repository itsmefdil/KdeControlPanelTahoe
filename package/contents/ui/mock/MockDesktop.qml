import QtQuick

// Mock desktop actions. Interface: overview(), screenMirroring()
QtObject {
    function overview() { console.log("[mock] KWin Overview") }
    function screenMirroring() { console.log("[mock] KScreen action selector") }
}
