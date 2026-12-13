import QtQuick
import QtQuick.Layouts
import "."

ItemBase {
    id: rgbItem
    property variant modelData

    height: colorLayout.implicitHeight +
            Units.dp(40) + roomExtra //default height + sliders

    RowLayout {
        id: row

        anchors {
            left: parent.left; leftMargin: Units.dp(8)
            right: parent.right; rightMargin: Units.dp(8)
            verticalCenter: parent.top
            //keep the row's top in place when the room line makes it taller
            verticalCenterOffset: Units.dp(22) + roomExtra / 2
        }

        AnimatedIcon {
            id: icon

            countImage: 9
            imageFilenameOn: "icon_light_00%1"
            imageFilenameOff: "icon_light_off"

            Layout.preferredHeight: height
            Layout.preferredWidth: width

            iconState: modelData.rgbColor.r > 0 ||
                       modelData.rgbColor.g > 0 ||
                       modelData.rgbColor.b > 0
        }

        IOName {
            color: icon.iconState?"#ffda5a":"#3ab4d7"
            font { family: calaosFont.fontFamily; weight: Font.ExtraLight; pointSize: 12 }
            text: modelData.ioName
            room: roomName
            clip: true
            Layout.fillWidth: true

            Behavior on color { ColorAnimation { duration: 200 } }
        }

        SensorStatusIcon {
            sensor: modelData
        }

        //buttons go from deactivate to activate, left to right: in a RowLayout
        //the declaration order is the visual order, unlike the anchors this
        //code used to rely on
        ItemButtonAction {
            id: btoff
            imageSource: "button_light_off"

            onButtonClicked: {
                feedbackAnim()
                modelData.sendFalse()
            }
        }

        ItemButtonAction {
            id: bton
            imageSource: "button_light_on"

            onButtonClicked: {
                feedbackAnim()
                modelData.sendTrue()
            }
        }
    }

    ColumnLayout {
        id: colorLayout

        anchors {
            left: parent.left; leftMargin: Units.dp(16)
            right: parent.right; rightMargin: Units.dp(16)
            top: row.bottom; bottomMargin: Units.dp(8)
        }

        MouseArea {
            id: currColor

            Layout.preferredWidth: Units.dp(130)
            Layout.minimumHeight: Units.dp(50)
            Layout.alignment: Qt.AlignRight

            Rectangle {
                anchors {
                    fill: parent
                    margins: Units.dp(10)
                    rightMargin: 0
                }
                border.color: Qt.rgba(200, 200, 200, 0.1)
                border.width: Units.dp(1)
                radius: Units.dp(4)
                color: "transparent"

                Rectangle {
                    anchors {
                        fill: parent
                        margins: Units.dp(4)
                    }
                    visible: !modelData.hasColorTemp
                    color: modelData.rgbColor
                }

                ColorTempSwatch {
                    visible: modelData.hasColorTemp
                    anchors.centerIn: parent
                    modelData: rgbItem.modelData
                }
            }

            onClicked: openColorPicker(modelData, function(c) {
                feedbackAnim()
                modelData.sendColor(c)
            })
        }
    }
}
