import QtQuick
import QtQuick.Layouts
import "."

//An IO's name and, under it, the room the IO belongs to. The room line is only
//there in lists that mix rooms (favorites): with an empty room this is the
//single ScrollingText it replaces, at the same height.
ColumnLayout {
    id: root

    property alias text: name.text
    //A real property, not an alias: the widgets put a Behavior on it
    property color color: Theme.blueColor
    property alias font: name.font
    property string room: ""

    spacing: 0

    ScrollingText {
        id: name
        objectName: "ioName"
        color: root.color
        clip: true
        Layout.fillWidth: true
    }

    RowLayout {
        objectName: "ioRoom"
        visible: root.room !== ""
        spacing: Units.dp(4)
        Layout.fillWidth: true

        Image {
            source: calaosApp.getPictureSized("icon_room")
            fillMode: Image.PreserveAspectFit
            sourceSize: Qt.size(Units.dp(12), Units.dp(12))
            Layout.preferredWidth: Units.dp(12)
            Layout.preferredHeight: Units.dp(12)
            opacity: 0.7
        }

        Text {
            objectName: "ioRoomText"
            color: Theme.mutedColor
            font { family: calaosFont.fontFamily; weight: Font.Light; pointSize: 9 }
            text: root.room
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }
}
