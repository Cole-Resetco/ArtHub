import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import ArtHub

Item {
    function log(msg) {
        logArea.append("Log: " + msg)
    }

    property int buttonIndex: -1
    property bool prohibitImport: true

    ImporterBridge { id: importer }
    CsvBridge { id: csvLoader }
    ImageStore {id: storage }

    ListModel {
        id: importButtons
        ListElement {name: "Load";      script: "ATF";       csvName:"import.csv";      color:'#b84cb8'}
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        // Tab Name
        Text {
            height: 20
            Layout.topMargin:15
            Layout.leftMargin:10
            text: "The Importer"
            color: "white"
            font.pixelSize: 30
        }
        // Divider
        Rectangle {
            height: 1
            Layout.fillWidth: true
            Layout.topMargin: 12
            color: '#aaa9a9'
        }
        RowLayout{
            Layout.topMargin: 10
            // Button Column
            ColumnLayout {
                Layout.preferredWidth: 300
                spacing: 10
                ListView { //List CSV Folder Delegate
                    clip: true
                    Layout.preferredWidth: 300
                    Layout.fillHeight: true
                    spacing: 10

                    model: FolderListModel {
                        folder: "file:///H:/" + versionName + "/configs"
                        nameFilters: ["*.csv"]
                        showDirs: false
                        sortField: FolderListModel.Name
                    }
                    delegate: Rectangle { //Button for each CSV file
                        required property var index
                        required property string fileBaseName
                        required property url fileUrl
                        Behavior on color { ColorAnimation { duration: 120 } }
                        width:  ListView.view.width
                        height: 44
                        radius: 12
                        x: 10
                        color:  if(buttonIndex === index) {
                            return importButtons.get(index).color
                        }else if(importButtonHover.containsMouse) {
                            return Qt.darker(importButtons.get(index).color, 1.5)
                        }else {
                            return "black"
                        }
                        Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: importButtons.get(index).name
                        font.pixelSize: 15
                        font.family: "Microsoft YaHei UI"
                        color: "white"
                        }
                        MouseArea {
                            id: importButtonHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked:  {
                                buttonIndex = index
                                csvLoader.load(fileUrl)
                                log("Loading csv: " + fileBaseName)
                            } 
                        }
                    }
                }
            }
    
            // Horizontal spacer between buttons and csv readout
            Item {
                Layout.fillWidth: true
            }
            ColumnLayout {
                Layout.preferredWidth: 600
                spacing: 10
                // List view for csv contents 
                Rectangle {
                    id: assetFeed
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    color: dropZone.containsDrag ? '#a9f8f3f3' : '#23f8f3f3'
                    ListView {
                        /* List all the fonts*/
                            // anchors.fill: parent; 
                            // model: Qt.fontFamilies()

                            // delegate: Item {
                            //     height: 40; 
                            //     width: ListView.view.width
                            //     Text {
                            //         anchors.centerIn: parent
                            //         text: modelData; 
                            //         font.family: modelData
                            //         font.pixelSize:15
                            //         color: "white"
                            //     }
                            // }
                        id: editor
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10
                        clip: true
                        model: csvLoader

                        delegate: Rectangle {
                            id: row
                            required property string link
                            required property int index
                            width: ListView.view.width
                            height: 30
                            radius:10
                            color: '#8a8a8a'
                            Text {
                                x:10
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.link
                                color: "white"
                            }
                        }
                    onCountChanged: prohibitImport = !count
                    }
                    DropArea {
                        id: dropZone
                        anchors.fill: parent

                        onDropped: (drop) => {
                            if (drop.hasUrls) {
                                log("Url:" + drop.urls)
                                storage.addImage(drop.urls)
                                drop.accept(csvLoader.addLink(drop.urls))
                            } else if (drop.hasHtmls) {
                                log("Html" + drop.htmls)
                                storage.addImage(drop.htmls)
                                drop.accept(csvLoader.addLink(drop.htmls))
                            } else {
                                log("No supported drop format")
                            }
                        }
                    }
                }
                RowLayout { // Bottom row with text field and import button
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        color: if (buttonIndex === -1) {
                            return '#a1414246'
                        } else {
                            return "black"
                        }
                        /* Using a TextInput because TextAreas allow newlines which we do not want */
                        TextInput{ //Text field at the bottom of the screen 
                            anchors.fill: parent
                            id: inputLine
                            text: ""
                            color: "white"
                            selectByMouse: true
                            persistentSelection: false
                            enabled: if (buttonIndex === -1) {
                                return false
                            } else {
                                return true
                            }
                            onAccepted: {
                                log(csvLoader.addLink(text))
                                clear()
                            }
                        }
                    }
                    Rectangle { // Import Button
                        width: 300
                        height: 44
                        radius: 12
                        x:10
                        Layout.alignment:Qt.AlignTop
                        Behavior on color { ColorAnimation { duration: 120 } }
                        color:  if((importButtonHover.containsMouse) && (!prohibitImport)) {
                            return '#95acf1'
                        }else if((buttonIndex === -1) || (importer.busy) || (prohibitImport)) {
                            return '#a1414246'
                        }else {
                            return importButtons.get(buttonIndex).color
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Import"
                            font.pixelSize:  15
                            font.family: "Microsoft YaHei UI"
                            color: "white"
                        }
                        MouseArea {
                            id: importButtonHover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: if((importer.busy) || (prohibitImport))  {
                                return
                            } else {
                                logArea.append("-")
                                importer.runScript([importButtons.get(buttonIndex).script])
                            }
                        }
                    }
                }
            }
        }
        // Middle Spacer
        // Terminal Column
        ColumnLayout {
            Layout.fillWidth: true
            Layout.maximumHeight: 200
            Layout.alignment: Qt.AlignBottom
            Layout.bottomMargin: 2

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                TextArea {
                    id: logArea
                    readOnly: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    background: Rectangle { color: '#111111' }
                    font.family: "Terminal"
                    onTextChanged: cursorPosition = length
                    wrapMode: Text.WordWrap
                }
            }
            Connections {
                target: importer
                function onLogLine(line) { logArea.append(line) }
            }
            Connections {
                target: storage
                function onFailed(message){ logArea.append("Drop failed: " + message) }
            }
        }
    }
}


