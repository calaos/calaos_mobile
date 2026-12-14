import QtQuick
import QtQuick.Layouts
import "."
import "ColorTempLogic.js" as Logic

//Colour temperature line of a dimmer: the name over its value, and the button
//that unfolds ColorTempControl under it. Folded by default.
Item {
    id: root

    property variant modelData
    property bool unfolded: false
    property color textColor: Theme.whiteColor

    implicitHeight: col.implicitHeight + (unfolded ? Units.dp(8) : 0)
    height: implicitHeight

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right }
        spacing: Units.dp(4)

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(Units.dp(48), labels.implicitHeight + Units.dp(12))

            RowLayout {
                anchors.fill: parent
                spacing: Units.dp(12)

                //The button keeps its width and the labels wrap in what is left:
                //a long translation makes the line taller, it never reaches the button
                ColumnLayout {
                    id: labels
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    spacing: Units.dp(2)

                    Text {
                        text: qsTr("Color temperature")
                        color: root.textColor
                        font { family: calaosFont.fontFamily; pixelSize: Units.dp(14) }
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }
                    Text {
                        text: Logic.valueText(root.modelData ? root.modelData.colorTemp : 0)
                        color: Theme.colorAlpha(root.textColor, 0.6)
                        font { family: calaosFont.fontFamily; pixelSize: Units.dp(12) }
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }
                }

                Rectangle {
                    Layout.preferredWidth: buttonRow.implicitWidth + Units.dp(24)
                    Layout.preferredHeight: Units.dp(32)
                    radius: height / 2
                    color: tap.pressed ? Theme.colorAlpha(Theme.blueColor, 0.15) : "transparent"
                    border {
                        width: Units.dp(1)
                        color: root.unfolded ? Theme.blueColor : Theme.borderColor
                    }

                    Row {
                        id: buttonRow
                        anchors.centerIn: parent
                        spacing: Units.dp(4)

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Adjust")
                            color: Theme.blueColor
                            font { family: calaosFont.fontFamily; pixelSize: Units.dp(14) }
                        }
                        ClimateIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: root.unfolded ? "chevronU" : "chevronD"
                            size: Units.dp(16)
                            color: Theme.blueColor
                        }
                    }
                }
            }

            //the whole line unfolds, not only the 32 dp button
            MouseArea {
                id: tap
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
