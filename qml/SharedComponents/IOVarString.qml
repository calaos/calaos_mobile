import QtQuick
import Calaos
import QtQuick.Layouts
import "."
import QuickFlux
import "../quickflux"

ItemBase {
    property variant modelData

    RowLayout {

        anchors {
            left: parent.left; leftMargin: Units.dp(8)
            right: parent.right; rightMargin: Units.dp(8)
            verticalCenter: parent.verticalCenter
        }

        IOName {
            id: name
            color: "#3ab4d7"
            font { family: calaosFont.fontFamily; weight: Font.ExtraLight; pointSize: 12 }
            text: modelData.stateString == ""?modelData.ioName:modelData.stateString
            room: roomName
            clip: true
            Layout.fillWidth: true
        }

        SensorStatusIcon {
            sensor: modelData
        }

        ItemButtonAction {
            id: btkb
            imageSource: "button_keyboard"

            onButtonClicked: {
                feedbackAnim()
                AppActions.openAskTextForIo(modelData)
            }

            visible: (modelData.rw || modelData.ioType === Common.StringOut) &&
                     modelData.ioType !== Common.StringIn
        }
    }
}
