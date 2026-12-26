import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell.Widgets
import qs

Item {
    id: tile
    required property var toplevel
    required property bool selected
    required property bool movable
    required property bool dragging
    signal hovered()
    signal picked()
    signal dragMoved(point position)
    signal dragEnded(bool drop)

    readonly property var size: toplevel?.lastIpcObject?.size
    readonly property real aspect: size?.[0] && size[1] ? size[0] / size[1] : 1.6
    readonly property string app: Apps.appName(toplevel)
    readonly property string title: toplevel?.title || app
    readonly property string icon: Apps.appIcon(toplevel)

    Item {
        anchors.centerIn: parent
        width: Math.max(1, Math.round(Math.min(tile.width - 12, (tile.height - 48) * tile.aspect)))
        height: Math.round(width / tile.aspect) + 36
        opacity: tile.dragging ? 0.4 : 1

        Rectangle {
            anchors.fill: preview
            anchors.margins: -5
            radius: Theme.radius + 3
            color: Theme.previewBackground
            border.color: tile.selected ? Theme.accent : Theme.previewBorder
            border.width: tile.selected ? 3 : 1
            Behavior on border.color { ColorAnimation { duration: Theme.animFast } }
        }

        ClippingRectangle {
            id: preview
            width: parent.width
            height: parent.height - 36
            radius: Theme.radius
            color: Theme.bgAlt

            ScreencopyView {
                id: shot
                anchors.fill: parent
                captureSource: tile.toplevel?.wayland ?? null
                live: tile.selected && !tile.dragging
                paintCursor: false
                constraintSize: Qt.size(width, height)
            }

            IconImage {
                anchors.centerIn: parent
                visible: !shot.hasContent
                implicitSize: Math.min(80, preview.height * 0.55, preview.width * 0.55)
                source: tile.icon
            }
        }

        RowLayout {
            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
            spacing: 8
            IconImage {
                implicitSize: 20
                source: tile.icon
            }
            Text {
                Layout.maximumWidth: Math.max(1, tile.width - 40)
                text: tile.title
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                color: tile.selected ? Theme.textStrong : Theme.textDim
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            anchors.margins: -5
            hoverEnabled: true
            preventStealing: true
            cursorShape: tile.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
            property point start
            property bool moved: false

            onPressed: e => {
                start = Qt.point(e.x, e.y);
                moved = false;
                tile.hovered();
            }
            onPositionChanged: e => {
                if (!pressed) { tile.hovered(); return; }
                if (!tile.movable || (moved && !tile.dragging)) return;
                if (!moved && Math.hypot(e.x - start.x, e.y - start.y) < Qt.styleHints.startDragDistance) return;
                moved = true;
                tile.dragMoved(mapToItem(null, e.x, e.y));
            }
            onReleased: if (tile.dragging) tile.dragEnded(true)
            onCanceled: if (tile.dragging) tile.dragEnded(false)
            onClicked: if (!moved) tile.picked()
        }
    }
}
