pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.themes as Themes

// Choose Themes.GruberDark (default) or Themes.SolarizedDark.
// For a custom palette, copy either file to themes/MyColors.qml and use Themes.MyColors.
Themes.GruberDark {
    readonly property string font:     "JetBrainsMono Nerd Font"

    readonly property int fontSize:    13
    readonly property int barHeight:   28   // the bar itself; it floats `gap` below the screen edge
    readonly property int radius:      8
    readonly property int pad:         14
    readonly property int gap:         12
    readonly property int barSpace:    gap + barHeight   // what the bar takes from the top of the screen

    readonly property real scrollSpeed: 1.65    // touchpad pixel deltas inside shell panels

    readonly property real dockScale:    0.9    // 1.0 = 40px icons; spacing and previews follow
    readonly property bool dockAutoHide: true   // false: always shown, windows keep clear of it like the bar
    readonly property real dockTrigger:  0.5    // share of the bottom edge, centred, that reveals it
    readonly property bool dockRunning:  true   // also show running apps that aren't pinned

    readonly property int dockIcon:    Math.round(40 * dockScale)
    readonly property int dockPad:     Math.round(4 * dockScale)
    readonly property int dockSpacing: Math.round(8 * dockScale)
    readonly property int dockInset:   Math.round(6 * dockScale)
    readonly property int dockSlot:    dockIcon + dockPad * 2
    readonly property int dockPitch:   dockSlot + dockSpacing
    readonly property int dockBodyH:   dockInset + dockSlot + Math.round(10 * dockScale)
    readonly property int dockEdge:    gap
    readonly property int dockSide:    Math.max(0, dockInset - dockSpacing / 2)
    readonly property int dockRadius:  Math.round(radius * 2 * dockScale)

    readonly property int animFast:    120
    readonly property int animNormal:  200

    // Some editors replace Theme.qml on save. A normal reload destroys this
    // timer before it fires, so only missed saves need an explicit reload.
    FileView {
        path: Quickshell.shellPath("Theme.qml")
        preload: false
        watchChanges: true
        onFileChanged: reloadFallback.restart()
    }
    Timer { id: reloadFallback; interval: 500; onTriggered: Quickshell.reload(false) }
}
