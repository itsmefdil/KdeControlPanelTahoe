import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../controls"
import "../theme"

// 1×1 round control with a single icon (Stage Manager, Screen Mirroring …).
GlassTile {
    id: tile

    property string iconName
    property string title

    radius: Tokens.radiusSmall
    interactive: true
    accessibleName: title

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Tokens.px(24)
        height: width
        source: Icons.src(tile.iconName)
        isMask: true
        color: tile.active ? Tokens.iconOn : Tokens.textColor
    }

    PC3.ToolTip {
        text: tile.title
        visible: tile.hovered
        delay: Kirigami.Units.toolTipDelay
    }
}
