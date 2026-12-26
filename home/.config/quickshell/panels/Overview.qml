import QtCore
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import qs.ui as Ui

PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    visible: ShellState.panelOn("overview", modelData)

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-overview"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    readonly property url wallpaper: StandardPaths.locate(StandardPaths.HomeLocation, "Pictures/wallpapers/wallpaper.png")
    readonly property int pad: Math.min(Theme.pad * 3, Math.round(height * 0.035))
    readonly property int gap: Theme.gap * 2
    readonly property var desktops: visible
        ? Hyprland.workspaces.values.filter(w => w.id > 0).sort((a, b) => a.id - b.id) : []
    property int browsedId: 0
    readonly property int desktopIndex: Math.max(0, desktops.findIndex(w => w.id === browsedId))
    readonly property int desktopId: desktops[desktopIndex]?.id ?? 0
    readonly property string query: search.text.trim().toLowerCase()
    readonly property bool searching: query !== ""
    readonly property var allApps: visible ? ShellState.overviewApps : []
    function workspaceId(t) { return t?.workspace?.id ?? t?.lastIpcObject?.workspace?.id ?? 0; }
    readonly property var apps: {
        if (!searching) return allApps.filter(t => workspaceId(t) === desktopId);
        const words = query.split(/\s+/);
        return allApps.filter(t => {
            if (workspaceId(t) <= 0) return false;
            const title = [Apps.appName(t), Apps.appClass(t), t.title].join(" ").toLowerCase();
            return words.every(word => title.includes(word));
        });
    }

    // Search uses one scrollable list. Keep the row boundaries for arrow navigation
    // across desktops with different numbers of matching windows.
    readonly property var layout: {
        const cells = [], headings = [], rows = [];
        const width = view.width, height = view.height;
        const groups = [];
        for (const app of apps) {
            const id = workspaceId(app);
            if (groups[groups.length - 1]?.id !== id) groups.push({ id, count: 0 });
            groups[groups.length - 1].count++;
        }
        const compact = groups.length > 1;
        const columns = compact ? Math.max(1, Math.min(5, Math.floor((width + gap) / 365)))
                                : Math.max(1, Math.ceil(Math.sqrt(apps.length)));
        const cellW = Math.floor((width + gap) / columns) - gap;
        const nrows = groups.reduce((total, group) => total + Math.ceil(group.count / columns), 0);
        const headingH = searching ? 36 : 0;
        const fit = Math.floor((height - groups.length * headingH + gap) / Math.max(1, nrows)) - gap;
        const cellH = compact ? Math.max(190, Math.min(Math.round(cellW * 0.58) + 48, fit))
                              : Math.max(155, fit);
        let top = 0;
        for (const group of groups) {
            if (searching) {
                headings.push({ id: group.id, y: top });
                top += headingH;
            }
            for (let i = 0; i < group.count; i += columns) {
                const length = Math.min(columns, group.count - i);
                const left = (width - length * (cellW + gap) + gap) / 2;
                const row = rows.length;
                rows.push({ start: cells.length, length });
                for (let col = 0; col < length; ++col)
                    cells.push({ x: Math.round(left + col * (cellW + gap)), y: top, row, col });
                top += cellH + gap;
            }
        }
        return { cells, headings, rows, cellW, cellH, height: Math.max(0, top - gap) };
    }

    property int current: 0
    onAppsChanged: if (current >= apps.length) current = Math.max(0, apps.length - 1)
    function resetSelection() {
        current = searching ? 0 : Math.max(0, apps.indexOf(Hyprland.activeToplevel));
        view.cancelFlick();
        view.contentY = 0;
    }
    onQueryChanged: resetSelection()
    onVisibleChanged: {
        if (!visible) {
            dragWindow = null;
            slide.stop();
            stage.x = 0;
            search.clear();
            return;
        }
        browsedId = Hyprland.focusedWorkspace?.id ?? 0;
        resetSelection();
        search.forceActiveFocus();
    }

    function browse(index, swipe) {
        if (!desktops.length || dragWindow) return;
        const target = Math.min(desktops.length - 1, Math.max(0, index));
        const direction = Math.sign(target - desktopIndex);
        search.clear();
        if (!direction) return;
        browsedId = desktops[target].id;
        resetSelection();
        slide.stop();
        stage.x = 0;
        if (swipe) {
            slide.from = direction * Math.min(180, view.width * 0.12);
            slide.start();
        }
    }

    function step(d, vertical) {
        if (!apps.length) return;
        const rows = layout.rows;
        const cell = layout.cells[current];
        if (vertical) {
            const row = rows[(cell.row + d + rows.length) % rows.length];
            current = row.start + Math.min(cell.col, row.length - 1);
        } else current = (current + d + apps.length) % apps.length;
        const y = layout.cells[current].y;
        if (y < view.contentY) view.contentY = Math.max(0, y - 36);
        else if (y + layout.cellH > view.contentY + view.height)
            view.contentY = y + layout.cellH - view.height;
    }

    function activate() {
        if (apps[current]) ShellState.overviewPick(apps[current]);
        else if (!searching && ShellState.overviewMode === "focus") ShellState.overviewExit(desktopId);
    }

    Connections {
        target: ShellState
        enabled: win.visible
        function onStepOverview(d) { win.browse(win.desktopIndex + d, true); }
        function onActivateOverview() { win.activate(); }
        function onAcceptOverviewDesktop() { ShellState.overviewExit(win.desktopId); }
    }

    property var dragWindow: null
    property point dragPos
    readonly property int dropId: {
        if (!dragWindow) return 0;
        const p = strip.mapFromItem(null, dragPos.x, dragPos.y);
        const id = strip.childAt(p.x, p.y)?.desktop?.id || 0;
        return id === workspaceId(dragWindow) ? 0 : id;
    }
    function finishDrag(drop) {
        const t = dragWindow, id = dropId;
        dragWindow = null;
        if (!drop || !t || !id) return;
        Hyprland.dispatch('hl.dsp.window.move({ window = "address:0x' + t.address
                          + '", workspace = ' + id + ', follow = false })');
    }

    // Let Hyprland retile both desktops before updating preview geometry.
    Connections {
        target: Hyprland
        enabled: win.visible
        function onRawEvent(e) {
            if (e.name === "movewindowv2" || e.name === "closewindow" || e.name === "openwindow")
                refresh.restart();
        }
    }
    Timer { id: refresh; interval: 90; onTriggered: if (win.visible) Hyprland.refreshToplevels() }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.overviewTop }
            GradientStop { position: 1; color: Theme.overviewBottom }
        }
        Image {
            anchors.fill: parent
            source: win.wallpaper
            sourceSize.width: win.modelData.width
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            opacity: 0.38
        }
        MouseArea { anchors.fill: parent; onClicked: ShellState.close() }
    }

    Rectangle {
        anchors { top: parent.top; left: parent.left; right: parent.right }
        height: strip.y + strip.height + win.gap * 0.8
        color: Theme.overviewShade
    }

    Row {
        id: strip
        anchors { top: parent.top; topMargin: win.gap; horizontalCenter: parent.horizontalCenter }
        spacing: Math.min(20, win.width * 0.014)
        readonly property real aspect: win.width / Math.max(1, win.height)
        readonly property int tileWidth: Math.floor(Math.min(242, win.width * 0.11,
            (win.width - win.pad * 2 + spacing) / Math.max(1, win.desktops.length) - spacing))

        Repeater {
            model: ScriptModel { values: win.desktops }
            delegate: Ui.OverviewDesktop {
                required property var modelData
                required property int index
                desktop: modelData
                windows: win.allApps.filter(t => win.workspaceId(t) === desktop.id)
                selected: desktop.id === win.desktopId
                dropTarget: desktop.id === win.dropId
                wallpaper: win.wallpaper
                width: strip.tileWidth
                height: Math.round(width / Math.max(0.5, strip.aspect)) + 26
                onChosen: win.browse(index)
            }
        }
    }

    Rectangle {
        id: searchBox
        anchors { top: strip.bottom; horizontalCenter: parent.horizontalCenter; topMargin: win.gap * 1.7 }
        width: Math.min(480, win.width * 0.65)
        height: 42
        radius: height / 2
        color: Theme.overviewSearch
        border.color: win.searching ? Theme.accent : Theme.overviewSearchBorder

        MouseArea { anchors.fill: parent; onClicked: search.forceActiveFocus() }

        Text {
            id: lens
            anchors { left: parent.left; leftMargin: 17; verticalCenter: parent.verticalCenter }
            text: ""
            font.family: Theme.font
            font.pixelSize: 15
            color: Theme.textDim
        }

        TextInput {
            id: search
            anchors { top: parent.top; bottom: parent.bottom; left: lens.right; leftMargin: 12
                      right: parent.right; rightMargin: 40 }
            verticalAlignment: TextInput.AlignVCenter
            focus: true
            clip: true
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSize + 1
            selectionColor: Theme.accent
            selectedTextColor: Theme.bg

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: search.text === "" && !search.inputMethodComposing
                text: "Search windows on all desktops"
                color: Theme.textDim
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
            }

            Keys.onPressed: e => {
                const ctrl = (e.modifiers & Qt.ControlModifier) !== 0;
                switch (e.key) {
                case Qt.Key_Escape:
                    if (win.dragWindow) win.finishDrag(false);
                    else if (search.text !== "") search.clear();
                    else ShellState.close();
                    break;
                case Qt.Key_PageDown: win.browse(win.desktopIndex + 1); break;
                case Qt.Key_PageUp: win.browse(win.desktopIndex - 1); break;
                case Qt.Key_Right: win.step(1);  break;
                case Qt.Key_Left:  win.step(-1); break;
                case Qt.Key_Down:  win.step(1, true);  break;
                case Qt.Key_Up:    win.step(-1, true); break;
                case Qt.Key_I: if (!ctrl) return; win.step(1);  break;
                case Qt.Key_H: if (!ctrl) return; win.step(-1); break;
                case Qt.Key_A: if (!ctrl) return; win.step(1, true);  break;
                case Qt.Key_E: if (!ctrl) return; win.step(-1, true); break;
                case Qt.Key_Return:
                case Qt.Key_Enter: win.activate(); break;
                default: return;
                }
                e.accepted = true;
            }
        }

        Text {
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            visible: search.text !== ""
            text: "×"
            font.pixelSize: 20
            color: Theme.text
            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                cursorShape: Qt.PointingHandCursor
                onClicked: search.clear()
            }
        }
    }

    Flickable {
        id: view
        anchors { top: searchBox.bottom; bottom: parent.bottom; horizontalCenter: parent.horizontalCenter
                  topMargin: win.gap; bottomMargin: ShellState.overviewMode === "focus" ? win.gap : win.pad + 14 }
        width: win.width - win.pad * 3
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick
        contentWidth: width
        contentHeight: win.layout.height

        Item {
            id: stage
            width: view.width
            height: Math.max(view.height, view.contentHeight)
            NumberAnimation on x {
                id: slide
                running: false
                to: 0
                duration: Theme.animNormal
                easing.type: Easing.OutCubic
            }

            Text {
                anchors.centerIn: parent
                visible: !win.apps.length
                text: win.searching ? "No matching windows" : "Desktop " + win.desktopId + " is empty"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize + 2
            }

            Repeater {
                model: win.layout.headings
                delegate: Text {
                    required property var modelData
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: modelData.y
                    text: "Desktop " + modelData.id
                    color: Theme.accent
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize + 1
                    font.bold: true
                    Rectangle {
                        anchors { verticalCenter: parent.verticalCenter; right: parent.left; rightMargin: Theme.pad }
                        width: Math.max(0, (view.width - parent.width) / 2 - Theme.pad)
                        height: 1
                        color: Theme.overviewDivider
                    }
                    Rectangle {
                        anchors { verticalCenter: parent.verticalCenter; left: parent.right; leftMargin: Theme.pad }
                        width: Math.max(0, (view.width - parent.width) / 2 - Theme.pad)
                        height: 1
                        color: Theme.overviewDivider
                    }
                }
            }

            Repeater {
                model: ScriptModel { values: win.apps }
                delegate: Ui.OverviewWindow {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property var cell: win.layout.cells[index]
                    toplevel: modelData
                    x: cell?.x ?? 0
                    y: cell?.y ?? 0
                    width: win.layout.cellW
                    height: win.layout.cellH
                    selected: win.current === index
                    movable: ShellState.overviewMode === "focus"
                    dragging: win.dragWindow === toplevel
                    onHovered: win.current = index
                    onPicked: ShellState.overviewPick(toplevel)
                    onDragMoved: position => {
                        win.dragPos = position;
                        win.dragWindow = toplevel;
                    }
                    onDragEnded: drop => win.finishDrag(drop)
                }
            }
        }
    }

    Ui.WheelScroll { anchors.fill: view; view: view; enabled: !win.dragWindow }
    Rectangle {
        visible: view.contentHeight > view.height
        anchors { left: view.right; leftMargin: Theme.gap }
        y: view.y + view.visibleArea.yPosition * view.height
        width: 4
        height: view.visibleArea.heightRatio * view.height
        radius: 2
        color: Theme.accent
        opacity: 0.65
    }
    Text {
        visible: ShellState.overviewMode !== "focus"
        anchors { bottom: parent.bottom; bottomMargin: 16; horizontalCenter: parent.horizontalCenter }
        text: ShellState.overviewMode === "shot" ? "Choose a window for the screenshot"
                                                : "Choose a window to record"
        color: Theme.textDim
        font.family: Theme.font
        font.pixelSize: Theme.fontSize - 1
    }

    Rectangle {
        visible: !!win.dragWindow
        x: win.dragPos.x - 30
        y: win.dragPos.y - 30
        width: 60
        height: 60
        radius: Theme.radius * 2
        color: Theme.surface
        border.color: win.dropId ? Theme.accent : Theme.border
        border.width: 2
        IconImage {
            anchors.centerIn: parent
            implicitSize: 36
            source: win.dragWindow ? Apps.appIcon(win.dragWindow) : ""
        }
    }
}
