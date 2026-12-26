import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs

Item {
    id: root
    readonly property int pitch: 14 + Theme.gap
    readonly property var workspaces: {
        const v = Hyprland.workspaces ? Hyprland.workspaces.values : [];
        return v.filter(w => w.id > 0).sort((a, b) => a.id - b.id);
    }
    readonly property int activeIndex: workspaces.findIndex(w => w.id === Hyprland.focusedWorkspace?.id)
    implicitWidth: workspaces.length * pitch
    implicitHeight: Theme.barHeight

    Repeater {
        model: root.workspaces
        delegate: Item {
            required property var modelData
            required property int index
            x: index * root.pitch
            width: root.pitch
            height: root.height

            Rectangle {
                anchors.centerIn: parent
                width: 12
                height: 6
                radius: 3
                color: parent.modelData.toplevels.values.length > 0 ? Theme.textDim : Theme.emptyWorkspace
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + parent.modelData.id + " })")
            }
        }
    }

    Rectangle {
        visible: root.activeIndex >= 0
        x: Math.max(0, root.activeIndex) * root.pitch
        anchors.verticalCenter: parent.verticalCenter
        width: root.pitch
        height: 6
        radius: 3
        color: Theme.accent
        Behavior on x {
            NumberAnimation {
                duration: 220
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.25, 0.75, 0.25, 1, 1, 1]
            }
        }
    }
}
