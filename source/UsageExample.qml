import QtQuick 2.0
import QtQuick.Controls 2.1

Item {
    width: 1024
    height: 640

    Rectangle {
        anchors.fill: parent
        color: "black"
    }

    Item {
        height: parent.height * 0.15 - Math.min(parent.width * 0.05, parent.height * 0.05)/2
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Math.min(parent.width * 0.05, parent.height * 0.05)
        anchors.rightMargin: Math.min(parent.width * 0.05, parent.height * 0.05)

        anchors.bottom: loader.top
        anchors.bottomMargin: parent.height * 0.05

        Rectangle {
            anchors.fill: parent
            anchors.margins: 5
            color: "#191919"
            radius: 15

            Text {
                id: textInput
                height: parent.height
                verticalAlignment: Text.AlignVCenter
                anchors.left: parent.left
                anchors.leftMargin: parent.height * 0.4
                text: "test"
                color: "white"
                font.pixelSize: 44
            }
        }
    }

    // dynamic linking
    Loader {
        id: loader
        height: parent.height * 0.5
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Math.min(parent.width * 0.05, parent.height * 0.05)
        anchors.rightMargin: Math.min(parent.width * 0.05, parent.height * 0.05)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.min(parent.width * 0.05, parent.height * 0.05)
        source: "file:///home/marco/Desktop/enetecRepos/mycomfort_files/files/config/qml-keyboard/source/Keyboard.qml"
        asynchronous: true

        onLoaded: {
            if(loader.item)
            {
                loader.item.source = "keyboard_365.xml"
                loader.item.rows = 4
                loader.item.columns = 10
                loader.item.target = textInput
            }
        }

        Connections {
            target: loader.item
            onEnterClicked: console.log("Enter!")
            onExitClicked: console.log("Exit!")
        }
    }
}
