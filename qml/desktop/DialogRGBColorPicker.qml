import QtQuick
import SharedComponents
import QtQuick.Layouts

Dialog {
    id: dlg
    closeOnDisconnect: true

    property var __callback: null
    property QtObject __item

    function openWithIO(item, cb) {
        __callback = cb
        __item = item
        show()
    }

    title: qsTr("Choose a color")
    text: qsTr("Change the color of the light")
    hasActions: true
    positiveButtonText: qsTr("Change color")
    positiveButtonEnabled: !whiteMode
    negativeButtonText: qsTr("Cancel")

    onAccepted: {
        __callback(colorPreview)
    }

    on__ItemChanged: {
        colorPreview = __item.rgbColor
        slider_red.value = __item.rgbColor.r * 255
        slider_green.value = __item.rgbColor.g * 255
        slider_blue.value = __item.rgbColor.b * 255
    }

    readonly property bool hasCt: __item ? __item.hasColorTemp : false
    readonly property bool whiteMode: hasCt && __item.colorMode === "temp"
    property alias colorPreview: colorPrev.color

    function updatePreview() {
        colorPreview = Qt.rgba(slider_red.value / 255.0, slider_green.value / 255.0, slider_blue.value / 255.0, 1)
    }

    ColumnLayout {
        id: slidersLayout

        anchors {
            left: parent.left; leftMargin: Units.dp(16)
            right: parent.right; rightMargin: Units.dp(16)
        }

        ColorModeSwitch {
            visible: hasCt
            Layout.fillWidth: true
            modelData: dlg.__item
            lastColor: colorPreview
        }

        ColorTempControl {
            visible: hasCt && whiteMode
            Layout.fillWidth: true
            modelData: dlg.__item
        }

        CalaosSlider {
            id: slider_red
            visible: !whiteMode
            Layout.fillWidth: true

            live: true
            from: 0; to: 255
            onValueChanged: updatePreview()

            property color currentColor: Qt.hsla(slider_red.value / 255.0, 1, 0.5, 1)

            customBackground: Item {
                Rectangle {
                    anchors.centerIn: parent
                    rotation: 90
                    radius: 2
                    width: parent.height
                    height: parent.width
                    gradient: Gradient {
                        GradientStop { position: 0; color: "red" }
                        GradientStop { position: 1; color: "black" }
                    }
                }
            }
        }

        CalaosSlider {
            id: slider_green
            visible: !whiteMode
            Layout.fillWidth: true

            live: true
            from: 0; to: 255
            onValueChanged: updatePreview()

            customBackground: Item {
                Rectangle {
                    anchors.centerIn: parent
                    rotation: 90
                    radius: 2
                    width: parent.height
                    height: parent.width
                    gradient: Gradient {
                        GradientStop { position: 0; color: "green" }
                        GradientStop { position: 1; color: "#6d6d6d" }
                    }
                }
            }
        }

        CalaosSlider {
            id: slider_blue
            visible: !whiteMode
            Layout.fillWidth: true

            live: true
            from: 0; to: 255
            onValueChanged: updatePreview()

            customBackground: Item {
                Rectangle {
                    anchors.centerIn: parent
                    rotation: 90
                    radius: 2
                    width: parent.height
                    height: parent.width
                    gradient: Gradient {
                        GradientStop { position: 0; color: "blue" }
                        GradientStop { position: 1; color: "#6d6d6d" }
                    }
                }
            }
        }

        Rectangle {
            visible: !whiteMode

            Layout.fillWidth: true
            Layout.preferredHeight: Units.dp(100)

            border.color: Qt.rgba(200, 200, 200, 0.1)
            border.width: Units.dp(1)
            radius: Units.dp(4)
            color: "transparent"

            Rectangle {
                id: colorPrev
                anchors {
                    fill: parent
                    margins: Units.dp(4)
                }
            }
        }
    }
}
