import QtQuick
import QtQuick.Layouts
import "."
import "ColorTempLogic.js" as Logic

//Foldable "Color temperature" line under a Dimmer's brightness slider.
Item {
    id: root

    property variant modelData
    property bool unfolded: false
    property color textColor: Theme.whiteColor

    implicitHeight: col.implicitHeight
    height: implicitHeight

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right }
        spacing: Units.dp(4)

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Units.dp(44)

            RowLayout {
                anchors.fill: parent
                spacing: Units.dp(8)

                Text {
                    text: qsTr("Color temperature")
                    color: root.textColor
                    font { family: calaosFont.fontFamily; pixelSize: Units.dp(14) }
                }
                Text {
                    text: Logic.valueText(root.modelData ? root.modelData.colorTemp : 0)
                    color: Theme.colorAlpha(root.textColor, 0.6)
                    font { family: calaosFont.fontFamily; pixelSize: Units.dp(14) }
                    Layout.fillWidth: true
                }
                Text {
                    text: qsTr("Adjust")
                    color: Theme.blueColor
                    font { family: calaosFont.fontFamily; pixelSize: Units.dp(14) }
                }
                ClimateIcon {
                    name: root.unfolded ? "chevronU" : "chevronD"
                    size: Units.dp(16)
                    color: Theme.blueColor
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.unfolded = !root.unfolded
            }
        }

        ColorTempControl {
            visible: root.unfolded
            Layout.fillWidth: true
            modelData: root.modelData
            textColor: root.textColor
        }
    }
}
