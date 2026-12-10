import QtQuick
import "."

CalaosItemBase {
    id: baseItem

    width: parent.width

    //Room the item belongs to, shown under its name. Set by ItemListView
    //only in lists that mix rooms (favorites); empty everywhere else.
    property string roomName: ""
    //Height the room line adds: items with a height of their own add it too
    readonly property real roomExtra: roomName !== "" ? Units.dp(16) : 0

    //default 1 row height
    height: Units.dp(40) + roomExtra
    enabled: false

    function feedbackAnim() {
        __inBorder.state = "pressed"
        animTimer.restart()
    }

    Timer {
        id: animTimer
        interval: 300
        repeat: false
        running: false
        triggeredOnStart: false
        onTriggered: {
            __inBorder.state = "released"
        }
    }
}

