import QtQuick
import QtQuick.Layouts
import "."
import "ColorTempLogic.js" as Logic

//Couleur | Blanc segmented control of an RGB lamp with temperature. The active
//segment follows color_mode: a tap only sends the command, the echo flips it.
RowLayout {
    id: root

    property variant modelData
    //colour resent when going back to colour mode
    property color lastColor: modelData ? modelData.rgbColor : "white"

    readonly property bool white: modelData && modelData.colorMode === "temp"

    spacing: 0

    Repeater {
        model: [ { white: false, label: qsTr("Color") }, { white: true, label: qsTr("White") } ]

        delegate: Item {
            id: seg
            required property var modelData
            readonly property bool active: root.white === modelData.white

            Layout.fillWidth: true
            Layout.preferredHeight: Units.dp(44)

            Text {
                anchors.centerIn: parent
                text: seg.modelData.label
                color: seg.active ? Theme.whiteColor : Theme.mutedColor
                font { family: calaosFont.fontFamily; pixelSize: Units.dp(16) }
            }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: Units.dp(3)
                color: seg.active ? Theme.blueColor : Theme.borderColor
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (seg.active || !root.modelData)
                        return
                    if (seg.modelData.white)
                        root.modelData.sendColorTemp(Logic.whiteTarget(
                            root.modelData.colorTemp,
                            root.modelData.colorTempMin, root.modelData.colorTempMax))
                    else
                        root.modelData.sendColor(root.lastColor)
                }
            }
        }
    }
}
