import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "theme"
import "backends"

PlasmoidItem {
    id: root

    // Backends are created once and shared by every tile and page.
    readonly property QtObject backends: Backends {}

    Binding { target: Tokens; property: "scale"; value: Plasmoid.configuration.scale / 100 }
    Binding { target: Tokens; property: "tileOpacity"; value: Plasmoid.configuration.tileOpacity / 100 }
    Binding { target: Tokens; property: "animationsEnabled"; value: Plasmoid.configuration.animations }
    Binding { target: Tokens; property: "revealEnabled"; value: Plasmoid.configuration.revealAnimation }

    Plasmoid.icon: "preferences-system"
    toolTipMainText: i18n("Control Center")
    toolTipSubText: ""

    switchWidth: Tokens.popupWidth
    switchHeight: Tokens.popupHeight

    compactRepresentation: CompactRepresentation {
        plasmoidItem: root
    }

    fullRepresentation: FullRepresentation {
        backends: root.backends
        expanded: root.expanded
    }
}
