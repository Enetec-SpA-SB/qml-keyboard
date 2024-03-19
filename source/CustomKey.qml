import QtQuick 2.0

Item {
    id: key

    property string mainLabel: "A"
    property var secondaryLabels: [];

    property var keyPosition: 0

    property var iconSource

    property color keyColor: "#404040"
    property color keyPressedColor: "grey"
    property int keyBounds: 2
    property int keyRadius: 2

    property var mainFontFamily: "Droid Sans"
    property color mainFontColor: "white"
    property int mainFontSize: 59

//    property var secondaryFontFamily: "Droid Sans"
//    property color secondaryFontColor: "white"
//    property int secondaryFontSize: 18

//    property bool secondaryLabelVisible: true

    property bool isChekable;
    property bool isChecked;

    property bool upperCase;

    property bool isChar: true; // characters

    signal clicked()
    signal longPress()
    signal released()
    signal alternatesClicked(string symbol)

    Rectangle {
        id: backgroundItem
        anchors.fill: parent
        anchors.margins: key.keyBounds
        color: (key.isChecked || mouseArea.pressed) ?  Qt.lighter(key.keyColor) : key.keyColor
        radius: key.keyRadius

        Image {
            id: icon
            anchors.centerIn: parent
            visible: iconSource ? true : false
            source: iconSource
			width: key.width * 0.6
			height: key.height * 0.6
            sourceSize.width: width
            sourceSize.height: height
            fillMode: Image.PreserveAspectFit
        }

        Text {
            id: mainLabelItem
            anchors.centerIn: parent
            text: mainLabel
            color: mainFontColor
            visible: iconSource ? false : true

            font.pixelSize: mainFontSize
            font.family: mainFontFamily
            font.capitalization: upperCase ? Font.AllUppercase : Font.MixedCase
        }
    }

    Timer {
        id: clickFeedbackTimer
        interval: 150
        onTriggered: clickFeedback.visible = false
        running: false
    }

    Rectangle {
        id: clickFeedback
        visible: false
        anchors.bottom: backgroundItem.top
        anchors.horizontalCenter: backgroundItem.horizontalCenter
        color: key.keyPressedColor
        height: backgroundItem.height * 1.6
        width: backgroundItem.width * 1.2
        radius: 10

        Text {
            anchors.centerIn: parent
            text: mainLabel
            font.pixelSize: mainFontSize * 2
            font.weight: Font.Light
            font.family: mainFontFamily
            font.capitalization: upperCase ? Font.AllUppercase :
                                                     Font.MixedCase
            color: mainLabelItem.color
        }
    }

    Row {
        id: alternatesRow
        property int selectedIndex: -1
        visible: false

        anchors.bottom: backgroundItem.top
        anchors.left: keyPosition < 0.5 ? backgroundItem.left : undefined
        anchors.right: keyPosition < 0.5 ? undefined : backgroundItem.right

        Repeater {
            model: secondaryLabels.length

            Rectangle {
                property bool isSelected: alternatesRow.selectedIndex == index
                color: isSelected ? mainLabelItem.color : key.keyPressedColor
                height: backgroundItem.height
                width: backgroundItem.width

                Text {
                    anchors.centerIn: parent
                    text: secondaryLabels[ index ]
                    font: mainLabelItem.font
                    color: isSelected ? key.keyPressedColor : mainLabelItem.color
                }
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        onPressAndHold: {
            if(secondaryLabels.length > 0)
                alternatesRow.visible = true
            else
                key.longPress()
        }
        onClicked: {
            if (key.isChekable) key.isChecked = !key.isChecked
            if (key.isChar)
            {
                clickFeedback.visible = true
                clickFeedbackTimer.start()
            }
            key.clicked()
        }

        onReleased: {
            key.released()
            alternatesRow.visible = false
            if (alternatesRow.selectedIndex > -1)
                key.alternatesClicked(secondaryLabels[alternatesRow.selectedIndex])
        }

        onMouseXChanged: {
            var delta = keyPosition < 0.5 ? 0 : (alternatesRow.width - backgroundItem.width)
            alternatesRow.selectedIndex =
            (mouseY < 0 && mouseX + delta > 0 && mouseY < alternatesRow.width) ?
                        Math.floor((mouseX + delta) / backgroundItem.width) :
                        -1;
        }
    }
}
