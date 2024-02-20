import QtQuick 2.0
import QtQuick.XmlListModel 2.0

Item {
    id: keyboard

    width: 1024
    height: 640

    property int rows: 4;
    property int columns: 10;

    property string source: "keyboard_one.xml"
    property var target;

//    property color backgroundColor: "transparent"

//    property var keyImageLeft: "icons/button_bkg_left.png"
//    property var keyImageRight: "icons/button_bkg_right.png"
//    property var keyImageCenter: "icons/button_bkg_center.png"

    property color keyPressedColor: "grey" // secondary labels

    property int keyBounds: 5
    property int keyRadius: 10

    property var mainFontFamily: "Droid Sans"
    property color mainFontColor: "white"
    property int mainFontSize: 24

//    property var secondaryFontFamily: "Droid Sans"
//    property color secondaryFontColor: "white"
//    property int secondaryFontSize: 18

//    property bool secondaryLabelsVisible: false

    property bool doSwitchSource: true

    property bool allUpperCase: false
    property bool allUpperCaseFixed: false

    signal keyClicked(string key)
    signal switchSource(string source)
    signal enterClicked()
    signal exitClicked()

    Item {
        id: root
        anchors.fill: parent
//        color: backgroundColor

        property int keyWidth: keyboard.width / columns;
        property int keyHeight: keyboard.height / rows;

        property int xmlIndex: 1

//        Text {
//            id: proxyMainTextItem
//            color: keyboard.mainFontColor
//            font.pointSize: keyboard.mainFontSize
//            font.weight: Font.Light
//            font.family: keyboard.mainFontFamily
//            font.capitalization: keyboard.allUpperCase ? Font.AllUppercase :
//                                                     Font.MixedCase
//            verticalAlignment: Text.AlignVCenter
//            horizontalAlignment: Text.AlignHCenter
//        }

//        Text {
//            id: proxySecondaryTextItem
//            color: keyboard.secondaryFontColor
//            font.pointSize: keyboard.secondaryFontSize
//            font.weight: Font.Light
//            font.family: keyboard.secondaryFontFamily
//            font.capitalization: keyboard.allUpperCase ? Font.AllUppercase : Font.MixedCase
//            verticalAlignment: Text.AlignVCenter
//            horizontalAlignment: Text.AlignHCenter
//        }

        Column {
            id: column
            anchors.centerIn: parent

            Repeater {
                id: rowRepeater

                model: XmlListModel {
                    id: keyboardModel
                    source: keyboard.source
                    query: "/Keyboard/Row"

                    Behavior on source {
                        NumberAnimation {
                            easing.type: Easing.InOutSine
                            duration: 100
                        }
                    }
                }

                Row {
                    id: keyRow
                    property int rowIndex: index
                    anchors.horizontalCenter: if(parent) parent.horizontalCenter

                    Repeater {
                        id: keyRepeater

                        model: XmlListModel {
                            source: keyboard.source
                            query: "/Keyboard/Row[" + (rowIndex + 1) + "]/Key"

                            XmlRole { name: "labels"; query: "@labels/string()" }
                            XmlRole { name: "ratio"; query: "@ratio/number()" }
                            XmlRole { name: "icon"; query: "@icon/string()" }
                            XmlRole { name: "checkable"; query: "@checkable/string()" }
                            XmlRole { name: "color"; query: "@color/string()" }
                        }

                        CustomKey {
                            id: key
                            width: root.keyWidth * ratio
                            height: root.keyHeight
                            iconSource: icon
                            mainFontFamily: keyboard.mainFontFamily //proxyMainTextItem.font
                            mainFontColor: keyboard.mainFontColor //proxyMainTextItem.color
                            mainFontSize: keyboard.mainFontSize //proxyMainTextItem.font.pointSize
//                            secondaryFontFamily: proxySecondaryTextItem.font
//                            secondaryFontColor: proxySecondaryTextItem.color
//                            secondaryLabelVisible: keyboard.secondaryLabelsVisible
                            keyColor: color //keyboard.keyColor
//                            keyImageLeft: keyboard.keyImageLeft
//                            keyImageRight: keyboard.keyImageRight
//                            keyImageCenter: keyboard.keyImageCenter
                            keyPressedColor: keyboard.keyPressedColor
                            keyPosition: index / keyboard.columns
                            keyBounds: keyboard.keyBounds
                            keyRadius: keyboard.keyRadius
                            isChar: command === undefined
                            isChekable: checkable
                            isChecked: isChekable &&
                                       command &&
                                       command === "shift" &&
                                       keyboard.allUpperCase
                            upperCase: keyboard.allUpperCase

                            property var command
                            property var params: labels

                            onParamsChanged: {
                                var labelSplit;

                                if(params[0] === '|')
                                {
                                    mainLabel = '|'
                                    labelSplit = params
                                }
                                else
                                {
                                    labelSplit = params.split(/[|]+/)

                                    if (labelSplit[0] === '!')
                                        mainLabel = '!';
                                    else
                                        mainLabel = params.split(/[!|]+/)[0].toString();
                                }

                                if (labelSplit[1]) secondaryLabels = labelSplit[1];

                                if (labelSplit[0] !== '!')
//                                    command = params.split(/[!|]+/)[1];
//                                else
                                    command = params.split(/[!]+/)[1];
                            }

                            onClicked: {
                                if (command)
                                {
                                    var commandList = command.split(":");

                                    switch(commandList[0])
                                    {
                                        case "source":
                                            keyboard.allUpperCase = false
                                            keyboard.switchSource(commandList[1])
                                            if(doSwitchSource) keyboard.source = commandList[1]
                                            return;
                                        case "shift":
                                            keyboard.allUpperCase = !keyboard.allUpperCase
                                            keyboard.allUpperCaseFixed = false
                                            return;
                                        case "backspace":
                                            keyboard.keyClicked('\b');
                                            target.text = target.text.substring(0,target.text.length-1)
                                            return;
                                        case "enter":
                                            keyboard.allUpperCase = false
                                            keyboard.enterClicked()
                                            return;
                                        case "tab":
                                            keyboard.keyClicked('\t');
                                            target.text = target.text + "   "
                                            return;
                                        case "exit":
                                            keyboard.allUpperCase = false
                                            keyboard.exitClicked()
                                            return;
                                        case "space":
                                            keyboard.keyClicked(' ');
                                            target.text = target.text + " "
                                            return;
                                        default: return;
                                    }
                                }
                                if (mainLabel.length === 1)
                                    root.emitKeyClicked(mainLabel);

                                if(!keyboard.allUpperCaseFixed)
                                    keyboard.allUpperCase = false
                            }
                            onAlternatesClicked: root.emitKeyClicked(symbol);
                            onLongPress: {
                                if (command)
                                {
                                    var commandList = command.split(":");

                                    switch(commandList[0])
                                    {
                                        case "backspace":
                                            backspaceTimer.start()
                                            return;
                                        case "shift":
                                            keyboard.allUpperCaseFixed = !keyboard.allUpperCaseFixed
                                            keyboard.allUpperCase = keyboard.allUpperCaseFixed
                                            return;
                                        default: return;
                                    }
                                }
                            }
                            onReleased: backspaceTimer.stop()

                            Timer {
                                id: backspaceTimer
                                interval: 50
                                running: false
                                repeat: true
                                onTriggered: {
                                    keyboard.keyClicked('\b');
                                    target.text = target.text.substring(0,target.text.length-1)
                                }
                            }
                        }
                    }
                }
            }
        }

        function emitKeyClicked(text) {
            var emitText = keyboard.allUpperCase ? text.toUpperCase() : text;
            keyClicked( emitText );
            target.text = target.text + emitText
        }
    }
}

