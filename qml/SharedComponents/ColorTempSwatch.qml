import QtQuick
import QtQuick.Layouts
import "."
import "ColorTempLogic.js" as Logic

//Current light colour of an RGB lamp: a disc in colour mode, a tinted rounded
//square (with its temperature) in white mode.
RowLayout {
    id: root

    property variant modelData
    property color textColor: Theme.whiteColor
    readonly property bool white: modelData && modelData.hasColorTemp && modelData.colorMode === "temp"

    spacing: Units.dp(8)

    Rectangle {
        Layout.preferredWidth: Units.dp(28)
        Layout.preferredHeight: Units.dp(28)
        radius: root.white ? Units.dp(6) : width / 2
        color: root.white ? Logic.swatchColor(root.modelData.colorTemp) : root.modelData.rgbColor
        border { width: Units.dp(2); color: root.textColor }
    }

    Text {
        visible: root.white
        text: Logic.valueText(root.modelData ? root.modelData.colorTemp : 0)
        color: Theme.colorAlpha(root.textColor, 0.6)
        font { family: calaosFont.fontFamily; pixelSize: Units.dp(14) }
    }
}
