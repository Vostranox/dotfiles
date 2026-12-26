import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs

Item {
    id: tile
    required property var desktop
    required property var windows
    required property url wallpaper
    required property bool selected
    required property bool dropTarget
    signal chosen()

    readonly property var monitor: desktop?.monitor
    readonly property real scaleFactor: monitor?.scale || 1
    readonly property real logicalWidth: monitor?.width / scaleFactor || 1920
    readonly property real logicalHeight: monitor?.height / scaleFactor || 1200

    Rectangle {
        id: frame
        anchors { top: parent.top; left: parent.left; right: parent.right; bottom: label.top; bottomMargin: 8 }
        radius: Theme.radius + 3
        color: Theme.desktopPreview
        border.width: tile.dropTarget || tile.selected ? 3 : 1
        border.color: tile.dropTarget ? Theme.desktopDropBorder : tile.selected ? Theme.accent
                    : mouse.containsMouse ? Theme.textDim : Theme.desktopBorder
        Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

        Item {
            id: scene
            anchors.fill: parent
            anchors.margins: 5
            clip: true

            Image {
                anchors.fill: parent
                source: tile.wallpaper
                sourceSize.width: 320
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: 0.72
            }

            // Keep each miniature in monitor coordinates, including floating windows.
            Repeater {
                model: ScriptModel { values: tile.windows }
                delegate: Rectangle {
                    id: miniature
                    required property var modelData
                    readonly property var info: modelData?.lastIpcObject
                    readonly property var pos: info?.at || [0, 0]
                    readonly property var size: info?.size || [tile.logicalWidth, tile.logicalHeight]
                    x: Math.round((pos[0] - (tile.monitor?.x || 0)) * scene.width / tile.logicalWidth)
                    y: Math.round((pos[1] - (tile.monitor?.y || 0)) * scene.height / tile.logicalHeight)
                    width: Math.max(2, Math.round(size[0] * scene.width / tile.logicalWidth))
                    height: Math.max(2, Math.round(size[1] * scene.height / tile.logicalHeight))
                    z: info?.floating ? 1 : 0
                    color: Theme.bgAlt

                    ScreencopyView {
                        id: snapshot
                        anchors.fill: parent
                        captureSource: miniature.modelData?.wayland ?? null
                        live: false
                        paintCursor: false
                        constraintSize: Qt.size(width, height)
                    }
                    IconImage {
                        anchors.centerIn: parent
                        visible: !snapshot.hasContent
                        implicitSize: Math.min(26, parent.width, parent.height)
                        source: visible ? Apps.appIcon(miniature.modelData) : ""
                    }
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: Theme.radius
            color: tile.dropTarget ? Theme.desktopDrop
                 : mouse.containsMouse ? Theme.desktopHover : "transparent"
        }
    }

    Text {
        id: label
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        text: "Desktop " + tile.desktop.id
        color: tile.selected || tile.dropTarget || mouse.containsMouse ? Theme.textStrong : Theme.textDim
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: tile.selected

        Rectangle {
            anchors { right: parent.left; rightMargin: 7; verticalCenter: parent.verticalCenter }
            width: 5
            height: 5
            radius: 3
            color: Theme.accent
            visible: tile.desktop.focused
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.chosen()
    }
}
