import QtQuick
import org.kde.plasma.components as PC3
import "../theme"

// Small secondary heading inside a page ("Output", "Applications").
PC3.Label {
    leftPadding: Tokens.spacingSmall
    topPadding: Tokens.spacing
    bottomPadding: Tokens.spacingSmall
    color: Tokens.textSecondary
    font.pixelSize: Tokens.subtitleSize
    font.weight: Font.DemiBold
    elide: Text.ElideRight
}
