import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SharedComponents
import "../background/qml"

Item {

    property QtObject itemColor
    property var itemCallback

    //the shader paints over it; it is what the page shows when it cannot render
    Rectangle {
        anchors.fill: parent
        color: Theme.backgroundColor
    }

    CalaosBackground {
        anchors.fill: parent
    }

    onItemColorChanged: {
        colorPreview = itemColor.rgbColor
        slider_red.value = itemColor.rgbColor.r * 255
        slider_green.value = itemColor.rgbColor.g * 255
        slider_blue.value = itemColor.rgbColor.b * 255
    }

    readonly property bool hasCt: itemColor ? itemColor.hasColorTemp : false
    readonly property bool whiteMode: hasCt && itemColor.colorMode === "temp"
    property alias colorPreview: colorPrev.color

    function updatePreview() {
        colorPreview = Qt.rgba(slider_red.value / 255.0, slider_green.value / 255.0, slider_blue.value / 255.0, 1)
    }

    Flickable {
        id: listFlick

        ColumnLayout {
            id: slidersLayout

            anchors {
                left: parent.left; leftMargin: Units.dp(16)
                right: parent.right; rightMargin: Units.dp(16)
            }

            ColorModeSwitch {
                visible: hasCt
                Layout.fillWidth: true
                modelData: itemColor
                lastColor: colorPreview
            }

            ColorTempControl {
                visible: hasCt && whiteMode
                Layout.fillWidth: true
                modelData: itemColor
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

            //spacer
            Item { Layout.preferredHeight: Units.dp(20); Layout.fillWidth: true }

            CalaosItemBase {
                visible: !whiteMode
                text: qsTr("Set color")
                Layout.preferredWidth: Units.dp(200)
                Layout.preferredHeight: Units.dp(40)
                Layout.alignment: Qt.AlignHCenter
                onButtonClicked: itemCallback(colorPreview)
            }
        }

        contentHeight: slidersLayout.height
        contentWidth: parent.width
        width: parent.width
        height: parent.height - header.height
        y: header.height + Units.dp(20)
        flickableDirection: Flickable.VerticalFlick
    }

    ScrollBar { listObject: listFlick }

    ViewHeader {
        id: header
        headerLabel: itemColor.ioName
        iconSource: calaosApp.getPictureSized("icon_light_on")
    }
}
