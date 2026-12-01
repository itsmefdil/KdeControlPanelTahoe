import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_showConnectivity: connectivity.checked
    property alias cfg_showAirDrop: airDrop.checked
    property alias cfg_showNowPlaying: nowPlaying.checked
    property alias cfg_showFocus: focus.checked
    property alias cfg_showStageManager: stageManager.checked
    property alias cfg_showScreenMirroring: screenMirroring.checked
    property alias cfg_showDisplay: display.checked
    property alias cfg_showSound: sound.checked
    property string cfg_stageManagerEffect

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: connectivity
            Kirigami.FormData.label: i18n("Show tiles:")
            text: i18n("Wi-Fi, Bluetooth and AirDrop")
        }
        QQC2.CheckBox {
            id: airDrop
            leftPadding: Kirigami.Units.gridUnit
            text: i18n("AirDrop row (KDE Connect)")
            enabled: connectivity.checked
        }
        QQC2.CheckBox {
            id: nowPlaying
            text: i18n("Now Playing")
        }
        QQC2.CheckBox {
            id: focus
            text: i18n("Focus")
        }
        QQC2.CheckBox {
            id: stageManager
            text: i18n("Stage Manager")
        }
        QQC2.CheckBox {
            id: screenMirroring
            text: i18n("Screen Mirroring")
        }
        QQC2.CheckBox {
            id: display
            text: i18n("Display")
        }
        QQC2.CheckBox {
            id: sound
            text: i18n("Sound")
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.ComboBox {
            id: effect
            Kirigami.FormData.label: i18n("Stage Manager opens:")
            enabled: stageManager.checked
            textRole: "text"
            valueRole: "value"
            model: [
                { text: i18n("Overview"), value: "Overview" },
                { text: i18n("Desktop Grid"), value: "Grid View" }
            ]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_stageManagerEffect))
            onActivated: cfg_stageManagerEffect = currentValue
        }

        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            text: i18n("Tiles whose system component is not installed are hidden automatically. Remaining tiles are packed into the grid without gaps.")
        }
    }
}
