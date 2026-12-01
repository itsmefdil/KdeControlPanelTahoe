import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_scale: scaleSpin.value
    property alias cfg_tileOpacity: opacitySlider.value
    property alias cfg_animations: animationsCheck.checked
    property alias cfg_revealAnimation: revealCheck.checked
    property alias cfg_panelIconSize: iconSizeSlider.value

    Kirigami.FormLayout {
        QQC2.SpinBox {
            id: scaleSpin
            Kirigami.FormData.label: i18n("Scale:")
            from: 80
            to: 130
            stepSize: 5
            textFromValue: (value, locale) => value + "%"
            valueFromText: (text, locale) => parseInt(text)
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Panel icon size:")
            QQC2.Slider {
                id: iconSizeSlider
                from: 40
                to: 100
                stepSize: 5
                snapMode: QQC2.Slider.SnapAlways
            }
            QQC2.Label {
                text: Math.round(iconSizeSlider.value) + "%"
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Tile opacity:")
            QQC2.Slider {
                id: opacitySlider
                from: 40
                to: 100
                stepSize: 5
                snapMode: QQC2.Slider.SnapAlways
            }
            QQC2.Label {
                text: Math.round(opacitySlider.value) + "%"
            }
        }

        QQC2.CheckBox {
            id: animationsCheck
            Kirigami.FormData.label: i18n("Animations:")
            text: i18n("Enable animations")
        }

        QQC2.CheckBox {
            id: revealCheck
            text: i18n("Animate tiles when the popup opens")
            enabled: animationsCheck.checked
        }
    }
}
