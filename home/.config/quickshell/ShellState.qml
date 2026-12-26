pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland

Singleton {
    id: root

    property bool   osdVisible: false
    property real   osdValue: 0
    property string osdIcon: ""
    property bool   osdMuted: false

    function osd(icon, value, muted) {
        root.osdIcon    = icon;
        root.osdValue   = value;
        root.osdMuted   = muted === true;
        root.osdVisible = true;
        osdTimer.restart();
    }
    Timer { id: osdTimer; interval: 1600; onTriggered: root.osdVisible = false }

    property string tipText: ""
    property real   tipX: 0
    property bool   tipVisible: false
    property string tipScreen: ""

    function showTip(txt, x, screen) { root.tipText = txt; root.tipX = x; root.tipScreen = screen || ""; root.tipVisible = true; }
    function hideTip()               { root.tipVisible = false; }

    property bool barVisible: true
    property alias keepAwake: persist.keepAwake
    function toggleBar() { root.barVisible = !root.barVisible; }

    PersistentProperties {
        id: persist
        reloadableId: "shellState"
        property bool keepAwake: false
    }

    property bool dockAutoHide: Theme.dockAutoHide
    function toggleDockAutoHide() { root.dockAutoHide = !root.dockAutoHide; }

    function syncShellGaps() { Hyprland.dispatch("shellGaps(" + root.barVisible + ", " + !root.dockAutoHide + ")"); }
    onBarVisibleChanged: root.syncShellGaps()
    onDockAutoHideChanged: root.syncShellGaps()

    // Hyprland expects RRGGBBAA, while QML serializes translucent colors as AARRGGBB.
    function hyprColor(c) {
        const hex = [c.r, c.g, c.b, c.a].map(v => Math.round(v * 255).toString(16).padStart(2, "0")).join("");
        return '"rgba(' + hex + ')"';
    }
    function syncDesktop() {
        const colors = [Theme.accent, Theme.inactiveBorder, Theme.shadow].map(root.hyprColor);
        Hyprland.dispatch("shellColors(" + colors.join(", ") + ")");
        root.syncShellGaps();
        root.syncOverviewGestures();
    }
    Component.onCompleted: root.syncDesktop()

    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name === "custom" && e.data === "qs-launcher") root.toggle("launcher");
            if (e.name === "custom" && e.data === "qs-apps") root.toggle("apps");
            if (e.name === "custom" && e.data === "qs-close") root.close();
            if (e.name === "custom" && e.data === "qs-overview") root.toggleOverview();
            if (e.name === "custom" && e.data === "qs-overview-down") {
                if (root.inOverview) root.acceptOverviewDesktop();
                else root.close();
            }
            if (e.name === "configreloaded") root.syncDesktop();
            if (e.name === "closelayer" && root.pendingFocus?.layer === e.data) {
                const request = root.pendingFocus;
                root.pendingFocus = null;
                if (request.desktop)
                    Hyprland.dispatch("overviewFocus(" + request.desktop + ")");
                else root.focusToplevel(request.window, request.keepCursor, request.layer === "qs-overview");
            }
            if (e.name === "custom" && root.inOverview && e.data.startsWith("overviewstep,")) {
                const steps = Number(e.data.split(",")[1]);
                if (Number.isInteger(steps) && steps !== 0) root.stepOverview(steps);
            }
        }
    }

    property string panel: ""
    property string controlPage: ""

    readonly property string focusedScreen: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
    property string panelScreen: ""
    function onScreen(name, screen) { return name === "" || name === screen.name; }
    function panelOn(name, screen)  { return root.panel === name && root.onScreen(root.panelScreen, screen); }
    function screensFor(name) {
        if (root.panel !== name) return [];
        return Quickshell.screens.filter(screen => root.onScreen(root.panelScreen, screen));
    }
    function show(name, screen) {
        root.pendingFocus = null;
        root.panelScreen = screen || (root.panel !== "" ? root.panelScreen : root.focusedScreen);
        root.panel = name;
    }

    function toggle(name, screen) {
        if (root.panel === name && (!screen || screen === root.panelScreen)) { root.panel = ""; return; }
        root.show(name, screen);
        if (name === "control") root.controlPage = "";
    }
    function openControlPage(page, screen) {
        root.show("control", screen);
        root.controlPage = page;
    }
    function open(name, screen) { root.show(name, screen); }
    function close()            { root.panel = ""; }

    function toggleBluetoothDevice(device: BluetoothDevice): void {
        if (!device || device.pairing) return;
        if (device.state === BluetoothDeviceState.Connected) {
            device.disconnect();
            return;
        }
        if (device.state !== BluetoothDeviceState.Disconnected) return;
        if (device.paired) {
            device.connect();
            return;
        }

        // Watch only this request, even if its panel row disappears.
        function finishPairing() {
            if (device.pairing) return;
            device.pairingChanged.disconnect(finishPairing);
            if (!device.paired) return;

            device.trusted = true;
            if (device.state === BluetoothDeviceState.Disconnected) device.connect();
        }
        device.pairingChanged.connect(finishPairing);
        device.pair();
    }

    readonly property var overviewApps: {
        if (!root.inOverview) return [];
        const out = root.liveToplevels();
        out.sort((a, b) => {
            const oa = a.lastIpcObject || {}, ob = b.lastIpcObject || {};
            const wa = a.workspace?.id ?? oa.workspace?.id ?? 0;
            const wb = b.workspace?.id ?? ob.workspace?.id ?? 0;
            if (wa !== wb) return wa - wb;
            const pa = oa.at || [0, 0], pb = ob.at || [0, 0];
            return pa[0] !== pb[0] ? pa[0] - pb[0] : pa[1] - pb[1];
        });
        return out;
    }

    property string overviewMode: "focus"

    signal stepOverview(int d)
    signal acceptOverviewDesktop()
    signal activateOverview()
    signal resumed()

    readonly property bool inOverview: root.panel === "overview"
    onInOverviewChanged: root.syncOverviewGestures()
    function syncOverviewGestures() {
        Hyprland.dispatch("overviewGestures(" + root.inOverview + ")");
    }

    function overviewOpen(mode) {
        Hyprland.refreshToplevels();
        root.overviewMode = mode || "focus";
        root.show("overview");
    }

    function toggleOverview() {
        if (root.inOverview) root.close();
        else root.overviewOpen();
    }

    function overviewExit(desktop) {
        if (root.overviewMode === "focus" && desktop > 0 && desktop !== Hyprland.focusedWorkspace?.id)
            root.pendingFocus = { layer: "qs-overview", desktop };
        root.close();
    }

    function overviewPick(t) {
        const mode = root.overviewMode;
        root.overviewMode = "focus";
        if (mode === "shot")      Capture.window(t, false);
        else if (mode === "rec")  Capture.window(t, true);
        else                      root.focusAfterClose(t, false);
    }

    function focusToplevel(t, keepCursor, fromOverview) {
        if (!t) return false;
        const o = t.lastIpcObject;
        if (!o || o.mapped !== true) return false;
        const steps = [];
        const desktop = t.workspace?.id ?? o.workspace?.id;
        if (desktop !== undefined && (!fromOverview || desktop !== Hyprland.focusedWorkspace?.id))
            steps.push(fromOverview ? "overviewFocus(" + desktop + ")"
                                    : "hl.dsp.focus({ workspace = " + desktop + " })");
        steps.push("hl.dsp.focus({ window = \"address:0x" + t.address + "\" })");
        if (!keepCursor) {
            for (const s of steps) Hyprland.dispatch(s);
            return true;
        }
        Hyprland.dispatch("(function() local p = hl.get_cursor_pos(); "
            + steps.map(s => "hl.dispatch(" + s + "); ").join("")
            + "hl.dispatch(hl.dsp.cursor.move({ x = p.x, y = p.y })); return hl.dsp.no_op() end)()");
        return true;
    }

    // Hyprland rejects focus while the panel still owns exclusive keyboard input.
    property var pendingFocus: null
    function focusAfterClose(t, keepCursor) {
        root.pendingFocus = { layer: "qs-" + root.panel, window: t, keepCursor };
        root.close();
    }

    property bool   switcherOpen: false
    property var    switcherApps: []
    property int    switcherIndex: 0
    property string switcherScreen: ""

    function liveToplevels() {
        const vals = Hyprland.toplevels ? Hyprland.toplevels.values : [];
        const out = [];
        for (const t of vals) {
            if (!t) continue;
            const o = t.lastIpcObject;
            if (!o) continue;
            if (o.mapped !== true) continue;
            if (!t.wayland) continue;
            if (Apps.appClass(t) === "com.local.quake") continue;
            out.push(t);
        }
        return out;
    }

    // A new Wayland window can appear before Hyprland has its mapped state.
    // Coalesce bursts of opens and only re-query if something is still missing.
    Timer {
        id: toplevelSettle
        interval: 400
        onTriggered: {
            if (Hyprland.toplevels.values.some(t => t && !t.lastIpcObject?.mapped))
                Hyprland.refreshToplevels();
        }
    }
    property var mru: []

    function noteFocus(t) {
        if (!t || !t.address) return;
        const a = t.address;
        const l = [a];
        for (const x of root.mru) if (x !== a) l.push(x);
        root.mru = l;
    }

    Instantiator {
        model: Hyprland.toplevels

        onObjectAdded: toplevelSettle.restart()
        onObjectRemoved: {
            const live = new Set(Hyprland.toplevels.values.map(t => t?.address));
            root.mru = root.mru.filter(address => live.has(address));
        }

        delegate: Connections {
            required property var modelData
            target: modelData
            function onActivatedChanged() {
                if (modelData && modelData.activated) root.noteFocus(modelData);
            }
        }
    }

    function switchOpen() {
        Hyprland.refreshToplevels();
        const live = root.liveToplevels();
        const byAddr = {};
        for (const t of live) byAddr[t.address] = t;

        const out = [];
        for (const a of root.mru) {
            if (byAddr[a]) { out.push(byAddr[a]); delete byAddr[a]; }
        }
        const rest = [];
        for (const a in byAddr) rest.push(byAddr[a]);
        rest.sort((x, y) => {
            const fx = x.lastIpcObject ? x.lastIpcObject.focusHistoryID : 999;
            const fy = y.lastIpcObject ? y.lastIpcObject.focusHistoryID : 999;
            return fx - fy;
        });

        root.switcherApps = out.concat(rest);
        const first = root.switcherApps[0];
        root.switcherIndex = first && first.address === root.mru[0] && root.switcherApps.length > 1 ? 1 : 0;
        root.switcherScreen = root.focusedScreen;
        root.switcherOpen = root.switcherApps.length > 0;
    }

    function switchStep(delta) {
        if (!root.switcherOpen) {
            root.switchOpen();
            if (delta > 0) return;
            root.switcherIndex = 0;
        }
        const n = root.switcherApps.length;
        if (n === 0) return;
        root.switcherIndex = ((root.switcherIndex + delta) % n + n) % n;
    }

    function switchCommit() {
        if (!root.switcherOpen) return;

        const t = root.switcherApps[root.switcherIndex];
        root.switcherOpen = false;
        if (!t) return;
        const o = t.lastIpcObject;
        if (!o || o.mapped !== true) return;
        if (o && o.workspace && o.workspace.id !== undefined)
            Hyprland.dispatch("hl.dsp.focus({ workspace = " + o.workspace.id + " })");
        Hyprland.dispatch("hl.dsp.focus({ window = \"address:0x" + t.address + "\" })");
    }

    function switchCancel() { root.switcherOpen = false; root.switcherApps = []; }
}
