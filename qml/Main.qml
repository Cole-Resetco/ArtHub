import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import "tabs"

ApplicationWindow {

    property string versionName: "Arthub"

    id: root
    visible: true
    width: 1680
    height : 1050
    title: "Art Hub"
    color: "#14161b" 

    property int sideBarAmpEasing: 1
    property int sideBarAnimTIme: 300
    property bool sidebarExpand: true
    property int sidebarColBaseWidth: 67

    property int iconSize: 30
    property int currentTab: 0

    ListModel {
        id: tabModel
        ListElement {name: "Importer";  iconSource: "./assets/download.svg"}
        ListElement {name: "Images";    iconSource: "./assets/book.svg"}
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Sidebar
        Rectangle {
            id: sidebar
            Layout.preferredWidth: sidebarColBaseWidth
            Layout.fillHeight: true
            color: "#1c1f26"

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 7

                // Seperator
                Item {
                    width: parent.width
                    height: 2
                }
                // Expand Button
                Item {
                    id: expandLogo
                    width: iconSize
                    height: iconSize
                    x:6

                    Image {
                        sourceSize: Qt.size(iconSize * 4, iconSize * 4)
                        smooth: true
                        mipmap: true
                        fillMode: Image.PreserveAspectFit
                        id: headerImage
                        source: "./assets/expand.svg"
                        anchors.fill: parent
                        visible: false
                    }
                    MultiEffect {
                        source: headerImage
                        anchors.fill: headerImage
                        colorization: 1.0
                        brightness:1.0
                        colorizationColor: "white"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: { if(sidebarExpand) {
                            moveFlipOut.restart() 
                            sidebarExpand = false
                        } else {
                            moveFlipIn.restart()
                            sidebarExpand = true
                        }
                        }
                    }
                    // Expand Button Animations
                    ParallelAnimation {
                        id: moveFlipOut
                        SequentialAnimation {
                            NumberAnimation   {target: expandLogo; property: "x";                       to: 140; duration: sideBarAnimTIme; easing.type: Easing.InOutQuart; easing.amplitude: sideBarAmpEasing}
                            RotationAnimation {target: expandLogo; property: "rotation";                to: 180; duration: sideBarAnimTIme; easing.type: Easing.InOutQuart; easing.amplitude: sideBarAmpEasing}
                        }
                        NumberAnimation       {target: sidebar;    property: "Layout.preferredWidth";   to: 200; duration: sideBarAnimTIme; easing.type: Easing.InOutQuart; easing.amplitude: sideBarAmpEasing}
                    }
                    ParallelAnimation {
                        id: moveFlipIn
                        SequentialAnimation {
                            NumberAnimation   {target: expandLogo; property: "x";                        to: 7; duration: sideBarAnimTIme; easing.type: Easing.InOutQuart; easing.amplitude: sideBarAmpEasing}
                            RotationAnimation {target: expandLogo; property: "rotation";                 to: 0;  duration: sideBarAnimTIme; easing.type: Easing.InOutQuart; easing.amplitude: sideBarAmpEasing}
                        }
                        NumberAnimation       {target: sidebar;    property: "Layout.preferredWidth";    to: sidebarColBaseWidth; duration: sideBarAnimTIme; easing.type: Easing.InOutQuart; easing.amplitude: sideBarAmpEasing}
                    }
                }

                // Seperator
                Item {
                    width: parent.width
                    height: 2
                }

                // Dividing Line
                Rectangle {
                    width:parent.width
                    height:1
                    color: "white"
                }
                
                // Tabs
                Repeater {
                    model: tabModel
                    delegate: Rectangle {
                        width: parent.width
                        height: 44
                        radius: 4
                        color: if(root.currentTab === index) {
                            return "#3b82f6"
                        }else if(hover.containsMouse) {
                            return '#38828283'
                        }else {
                            return "transparent"
                        }
                        Behavior on color { ColorAnimation { duration: 120 } }

                        // Tab Icons
                        Item {
                            width: 24
                            height: 24
                            x:9
                            anchors.verticalCenter: parent.verticalCenter

                            Image {
                                sourceSize: Qt.size(96, 96)
                                smooth: true
                                mipmap: true
                                fillMode: Image.PreserveAspectFit
                                id: iconImage
                                source: iconSource
                                anchors.fill: parent
                                visible: false
                            }
                            MultiEffect {
                                source: iconImage
                                anchors.fill: iconImage
                                colorization: 1.0
                                brightness:1.0
                                colorizationColor: root.currentTab === index ? "#fdfdfd" : "#9aa0ab"
                            }
                        }

                        /* Ternary 
                        color: root.currentTab === index ? "#3b82f6"
                             : hover.containsMouse ? '#353636' : "transparent"
                        */
                        
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 40
                            Text {
                                Layout.fillWidth: true 
                                text: name
                                color: "white"
                                font.pixelSize: 15
                                elide: Text.ElideRight
                            }
                        }
                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.currentTab = index
                        }
                    }
                }
            }
        }

        // Tab Container (Calls tabs)
        Rectangle{                                                                                              
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            radius: 12
            color: '#0531669b'

            StackLayout {
                anchors.fill: parent
                currentIndex: root.currentTab

                ImporterTab {}
                ImagesTab {}
            }
        }   
    }
}