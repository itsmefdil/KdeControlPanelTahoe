import QtQuick
import "../theme"

// One bundled glyph (see theme/Icons.qml), tinted with `color`.
// A plain Image on an inline SVG: no icon-theme lookup, shared pixmap cache.
Image {
    id: glyph

    property string name
    property color color: Tokens.textColor

    source: Icons.url(name, color)
    sourceSize.width: width
    sourceSize.height: height
    fillMode: Image.PreserveAspectFit
    smooth: true
    opacity: color.a
}
