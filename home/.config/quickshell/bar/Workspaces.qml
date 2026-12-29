import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs

Item {
    id: root
    readonly property int markerWidth: 14
    readonly property int pitch: markerWidth + Theme.gap
    readonly property int inset: Theme.gap - (pitch - current.width) / 2
    readonly property var workspaces: {
        const v = Hyprland.workspaces ? Hyprland.workspaces.values : [];
        return v.filter(w => w.id > 0).sort((a, b) => a.id - b.id);
    }
    readonly property int activeIndex: workspaces.findIndex(w => w.id === Hyprland.focusedWorkspace?.id)
    implicitWidth: workspaces.length * pitch + 2 * inset
    implicitHeight: Theme.barHeight

    component Slide: NumberAnimation {
        duration: 220
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.25, 0.75, 0.25, 1, 1, 1]
    }

    Repeater {
        model: root.workspaces
        delegate: Item {
            required property var modelData
            required property int index
            x: root.inset + index * root.pitch
            width: root.pitch
            height: root.height

            Rectangle {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: root.activeIndex < 0 ? 0
                    : Math.sign(parent.index - root.activeIndex) * (current.width - width) / 2
                width: root.markerWidth
                height: 4
                radius: height / 2
                color: parent.modelData.toplevels.values.length > 0 ? Theme.textDim : Theme.emptyWorkspace
                Behavior on anchors.horizontalCenterOffset { Slide {} }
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
        id: current
        visible: root.activeIndex >= 0
        x: Theme.gap + Math.max(0, root.activeIndex) * root.pitch
        anchors.verticalCenter: parent.verticalCenter
        width: 24
        height: 6
        radius: height / 2
        color: Theme.accent
        Behavior on x { Slide {} }
    }
}
