import QtQuick
import QtQuick.Layouts
import "."
import "ColorTempLogic.js" as Logic

//Temperature slider, end captions and preset chips. set_ct goes out on release;
//the handle and value stay where it was released until the server echoes (1 %)
//or 4 s, then follow the server again. Chips only ever follow the server.
Item {
    id: root

    property variant modelData
    property color textColor: Theme.whiteColor
    //kelvin released and not yet echoed, 0 when none
    property int pendingK: 0

    readonly property int minK: modelData ? modelData.colorTempMin : 0
    readonly property int maxK: modelData ? modelData.colorTempMax : 0
    readonly property int currentK: modelData ? modelData.colorTemp : 0
    readonly property bool known: currentK > 0
    //what set_ct will carry on release while the handle is held
    readonly property int shownK: slider.pressed ? Logic.clampKelvin(slider.value, minK, maxK)
                                                  : (pendingK > 0 ? pendingK : currentK)

    onCurrentKChanged: {
        if (pendingK > 0 && Logic.near(currentK, pendingK))
            pendingK = 0
    }

    Timer {
        id: pendingTimer
        interval: 4000
        onTriggered: root.pendingK = 0
    }

    implicitHeight: col.implicitHeight
    height: implicitHeight

    function chipText(chip) {
        switch (chip.kind) {
        case "warm": return qsTr("Warm %1 K").arg(chip.kelvin)
        case "neutral": return qsTr("Neutral %1 K").arg(chip.kelvin)
        case "cold": return qsTr("Cold %1 K").arg(chip.kelvin)
        case "min": return qsTr("Min %1 K").arg(chip.kelvin)
        default: return qsTr("Max %1 K").arg(chip.kelvin)
        }
    }

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right }
        spacing: Units.dp(4)

        RowLayout {
            Layout.fillWidth: true
            spacing: Units.dp(12)

            CalaosSlider {
                id: slider
                Layout.fillWidth: true
                Layout.preferredHeight: Units.dp(44)
                live: true
                from: root.minK
                to: root.maxK
                stepSize: 1
                opacity: root.known ? 1 : 0.5

                Binding {
                    target: slider
                    property: "value"
                    value: root.known ? root.currentK : slider.from
                    when: !slider.pressed && root.pendingK === 0
                }

                onPressedChanged: {
                    if (pressed) {
                        root.pendingK = 0
                        pendingTimer.stop()
                    } else if (root.modelData) {
                        var k = Logic.clampKelvin(value, root.minK, root.maxK)
                        root.modelData.sendColorTemp(k)
                        if (!Logic.near(root.currentK, k)) {
                            root.pendingK = k
                            pendingTimer.restart()
                        }
                    }
                }

                customBackground: Component {
                    Rectangle {
                        radius: Units.dp(3)
                        //a 6 dp rail on a 4 dp background item
                        anchors.centerIn: parent
                        width: parent.width
                        height: Units.dp(6)
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Logic.swatchColor(root.minK) }
                            GradientStop { position: 0.2; color: Logic.swatchColor(root.minK + (root.maxK - root.minK) * 0.2) }
                            GradientStop { position: 0.5; color: Logic.swatchColor(root.minK + (root.maxK - root.minK) * 0.5) }
                            GradientStop { position: 0.8; color: Logic.swatchColor(root.minK + (root.maxK - root.minK) * 0.8) }
                            GradientStop { position: 1; color: Logic.swatchColor(root.maxK) }
                        }
                    }
                }

                handle: Rectangle {
                    visible: root.known || slider.pressed
                    width: Units.dp(20); height: Units.dp(20)
                    radius: width / 2
                    color: Logic.swatchColor(slider.value)
                    border { width: Units.dp(2); color: root.textColor }
                    x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                    y: slider.topPadding + (slider.availableHeight - height) / 2
                }
            }

            Rectangle {
                visible: !root.known && !slider.pressed
                Layout.preferredWidth: Units.dp(56)
                Layout.preferredHeight: Units.dp(14)
                radius: Units.dp(4)
                color: Theme.colorAlpha(root.textColor, 0.15)
            }

            Text {
                visible: root.known || slider.pressed
                text: Logic.valueText(root.shownK)
                color: root.textColor
                font { family: calaosFont.fontFamily; pointSize: 11 }
                Layout.minimumWidth: Units.dp(56)
                horizontalAlignment: Text.AlignRight
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Units.dp(4)
            Layout.rightMargin: Units.dp(4)

            Text {
                text: qsTr("Warm %1 K").arg(root.minK)
                color: Theme.mutedColor
                font { family: calaosFont.fontFamily; pixelSize: Units.dp(11) }
            }
            Item { Layout.fillWidth: true }
            Text {
                text: qsTr("Cold %1 K").arg(root.maxK)
                color: Theme.mutedColor
                font { family: calaosFont.fontFamily; pixelSize: Units.dp(11) }
            }
        }

        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Units.dp(4)
            spacing: Units.dp(8)

            Repeater {
                model: Logic.chips(root.minK, root.maxK)

                delegate: Rectangle {
                    id: chip
                    required property var modelData
                    readonly property bool on: Logic.chipActive(modelData, root.currentK)

                    height: Units.dp(44)
                    width: chipRow.implicitWidth + Units.dp(28)
                    radius: height / 2
                    color: "transparent"
                    border {
                        width: Units.dp(1)
                        color: on ? Theme.blueColor : Theme.borderColor
                    }

                    Row {
                        id: chipRow
                        anchors.centerIn: parent
                        spacing: Units.dp(8)

                        Rectangle {
                            width: Units.dp(14); height: Units.dp(14)
                            radius: width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: Logic.swatchColor(chip.modelData.kelvin)
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.chipText(chip.modelData)
                            color: chip.on ? Theme.blueColor : Theme.mutedColor
                            font { family: calaosFont.fontFamily; pointSize: 11 }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (root.modelData)
                                root.modelData.sendColorTemp(
                                    Logic.clampKelvin(chip.modelData.kelvin, root.minK, root.maxK))
                        }
                    }
                }
            }
        }
    }
}
