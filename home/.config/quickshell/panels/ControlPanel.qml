import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs
import qs.ui

PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    visible: ShellState.panelOn("control", modelData)

    anchors { top: true; left: true; right: true; bottom: true }
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-control"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }

    readonly property var sink:    Pipewire.defaultAudioSink
    readonly property var source:  Pipewire.defaultAudioSource
    readonly property var battery: UPower.displayDevice
    readonly property var wifiDev: {
        const d = Networking.devices ? Networking.devices.values : [];
        for (const x of d) if (x.type === DeviceType.Wifi) return x;
        return null;
    }

    readonly property var activeAp: {
        const d = win.wifiDev;
        if (!d) return null;
        if (d.networks) for (const n of d.networks.values) if (n.connected) return n;
        return d.network || null;
    }
    readonly property var player: Media.player

    property string page: ShellState.controlPage
    property var pskFor: null
    readonly property bool wifiOpen: win.visible && win.page === "wifi" && Networking.wifiEnabled
    readonly property bool wifiAvailable: Networking.wifiHardwareEnabled && !!win.wifiDev
    readonly property var wifiNetworks: {
        if (!win.wifiOpen || !win.wifiAvailable || !win.wifiDev.networks) return [];
        const networks = win.wifiDev.networks.values.slice();
        return networks.sort((a, b) => (b.signalStrength || 0) - (a.signalStrength || 0));
    }
    onWifiNetworksChanged: if (win.pskFor && !win.wifiNetworks.includes(win.pskFor)) win.pskFor = null
    onPskForChanged: if (!win.pskFor && win.visible) keys.forceActiveFocus()

    Binding {
        target: win.wifiDev
        property: "scannerEnabled"
        when: win.wifiOpen && win.wifiAvailable
        value: true
    }

    // The connected network can be cached. Time out the indicator only,
    // leaving the scanner enabled so late results still appear.
    readonly property bool waitingForWifi: win.wifiOpen && win.wifiAvailable
                                          && !win.wifiNetworks.some(n => !n.connected)
    Timer { id: wifiScan; running: win.waitingForWifi; interval: 12000 }

    Process { id: proc }
    function run(cmd) { proc.command = ["sh", "-c", cmd]; proc.running = true; ShellState.close(); }

    function audioNodes(sink) {
        const out = [];
        const v = Pipewire.nodes ? Pipewire.nodes.values : [];
        for (const n of v) {
            if (!n || n.isStream) continue;
            if (n.isSink !== sink) continue;
            if (!n.audio) continue;
            out.push(n);
        }
        return out;
    }
    function audioLabel(n) {
        if (!n) return "none";
        return n.description || n.nickname || n.name || "unknown";
    }

    PwObjectTracker {
        objects: win.visible && win.page === "audio" ? win.audioNodes(true).concat(win.audioNodes(false)) : []
    }

    Process { id: audioProc }
    function setAudioDevice(node, sink) {
        if (!node || !node.name) return;
        audioProc.command = ["pactl", sink ? "set-default-sink" : "set-default-source", node.name];
        audioProc.running = true;
    }

    readonly property int profile: PowerProfiles.profile
    function profileName(p) {
        return p === PowerProfile.PowerSaver ? "Power saver"
             : p === PowerProfile.Balanced   ? "Balanced"
             : "Performance";
    }

    KeyNav {
        id: nav
        container: col
        onIndexChanged: flick.currentRow = current()
    }

    function navReset() {
        nav.reset();
        flick.currentRow = null;
        flick.cancelFlick();
        flick.contentY = 0;
    }

    onVisibleChanged: {
        if (visible) { keys.forceActiveFocus(); win.navReset(); }
        else { win.pskFor = null; ShellState.controlPage = ""; }
    }
    onPageChanged: {
        win.navReset();
        const a = Bluetooth.defaultAdapter;
        if (a && a.enabled) a.discovering = (win.page === "bluetooth");
        win.pskFor = null;
    }

    MouseArea { anchors.fill: parent; onClicked: ShellState.close() }

    FocusScope {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onPressed: (e) => {
            const cur = nav.current();
            switch (e.key) {
            case Qt.Key_Escape:
                if (win.page !== "") ShellState.controlPage = ""; else ShellState.close();
                break;
            case Qt.Key_Down:  nav.step(1);  break;
            case Qt.Key_Up:    nav.step(-1); break;
            case Qt.Key_Right:
                if (cur && cur.navRight) cur.navRight();
                else if (cur && cur.hasToggle !== true) cur.navActivate();
                break;
            case Qt.Key_Left:
                if (cur && cur.navLeft) cur.navLeft();
                else if (win.page !== "") ShellState.controlPage = "";
                break;
            case Qt.Key_Return:
            case Qt.Key_Enter:
                if (cur) cur.navActivate();
                break;
            case Qt.Key_Tab:
            case Qt.Key_Backtab:
                if (cur && cur.hasToggle === true) cur.navActivate();
                break;
            default: return;
            }
            e.accepted = true;
        }
    }

    Rectangle {
        id: card
        anchors {
            top: parent.top; right: parent.right
            topMargin: (ShellState.barVisible ? Theme.barSpace : 0) + Theme.gap
            rightMargin: Theme.gap
        }
        Behavior on anchors.topMargin { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint } }
        width: 380
        height: Math.min(col.implicitHeight + Theme.pad * 2, win.height - anchors.topMargin - Theme.gap)
        radius: Theme.radius * 1.6
        color: Theme.bg
        border.color: Theme.border
        border.width: 1
        Behavior on height { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint } }

        MouseArea { anchors.fill: parent }

        Flickable {
            id: flick
            anchors.fill: parent
            anchors.margins: Theme.pad
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            contentWidth: width
            contentHeight: col.implicitHeight

            property Item currentRow
            function reveal() {
                if (!currentRow || height <= 0) return;
                cancelFlick();
                const y = currentRow.mapToItem(col, 0, 0).y;
                if (y < contentY) contentY = y;
                else if (y + currentRow.height > contentY + height)
                    contentY = y + currentRow.height - height;
            }
            onCurrentRowChanged: reveal()
            onHeightChanged: reveal()
            Connections {
                target: flick.currentRow
                function onYChanged() { flick.reveal(); }
                function onHeightChanged() { flick.reveal(); }
            }
        }
        WheelScroll { anchors.fill: flick; view: flick }

        ColumnLayout {
            id: col
            parent: flick.contentItem
            width: flick.width
            spacing: Theme.gap

            Row {
                visible: win.page !== ""
                label: "‹   " + (win.page === "wifi"      ? "Wi-Fi"
                               : win.page === "power"     ? "Power mode"
                               : win.page === "audio"     ? "Audio"
                                                          : "Bluetooth")
                highlight: true
                onClicked: ShellState.controlPage = ""

                RowLayout {
                    anchors { right: parent.right; rightMargin: Theme.pad; verticalCenter: parent.verticalCenter }
                    visible: win.wifiOpen && (!win.wifiAvailable || win.waitingForWifi)
                    spacing: 8

                    Shape {
                        visible: wifiScan.running
                        Layout.preferredWidth: 16
                        Layout.preferredHeight: 16
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: Theme.accent
                            strokeWidth: 2
                            capStyle: ShapePath.RoundCap
                            fillColor: "transparent"
                            PathAngleArc {
                                centerX: 8; centerY: 8
                                radiusX: 6; radiusY: 6
                                sweepAngle: 260
                            }
                        }
                        RotationAnimator on rotation {
                            running: wifiScan.running
                            from: 0; to: 360; duration: 900
                            loops: Animation.Infinite
                        }
                    }
                    Text {
                        text: !win.wifiAvailable ? "Wi-Fi unavailable"
                            : wifiScan.running ? "Scanning…"
                            : win.wifiNetworks.length ? "No other networks" : "No networks found"
                        color: Theme.textDim
                        font.family: Theme.font; font.pixelSize: Theme.fontSize - 1
                    }
                }
            }
            Row {
                visible: win.page === "wifi"
                label: "   Wi-Fi"
                hasToggle: true
                toggled: Networking.wifiEnabled
                onSwitched: Networking.wifiEnabled = !Networking.wifiEnabled
            }
            Row {
                visible: win.page === "bluetooth"
                label: "   Bluetooth"
                hasToggle: true
                toggled: Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled
                onSwitched: {
                    const a = Bluetooth.defaultAdapter;
                    if (!a) return;
                    a.enabled = !a.enabled;
                    a.discovering = a.enabled;
                }
            }
            Rectangle { visible: win.page !== ""; Layout.fillWidth: true; height: 1; color: Theme.surface }

            Repeater {
                // Keep the editor with its network when a scan reorders the list.
                model: ScriptModel { values: win.wifiNetworks }
                delegate: Rectangle {
                    id: network
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: networkRow.height + (editor.active ? editor.height + Theme.pad : 0)
                    radius: Theme.radius * 1.4
                    color: editor.active ? Theme.surface : "transparent"

                    Row {
                        id: networkRow
                        width: parent.width
                        Binding on color { when: editor.active; value: "transparent" }
                        label: "   " + (modelData.name || "(hidden)")
                        detail: (modelData.connected ? "connected  " : (modelData.known ? "saved  " : ""))
                              + Math.round((modelData.signalStrength || 0) * 100) + "%"
                        highlight: modelData.connected || editor.active
                        onClicked: {
                            if (!modelData.connected && !modelData.known && modelData.security) {
                                win.pskFor = editor.active ? null : modelData;
                                return;
                            }
                            win.pskFor = null;
                            if (modelData.connected) modelData.disconnect();
                            else modelData.connect();
                        }
                    }
                    Loader {
                        id: editor
                        anchors {
                            top: networkRow.bottom; left: parent.left; right: parent.right
                            leftMargin: Theme.gap; rightMargin: Theme.gap
                        }
                        active: win.pskFor !== null && win.pskFor === network.modelData
                        onLoaded: {
                            forceActiveFocus();
                            // Keep the expanding network row in view.
                            flick.currentRow = network;
                        }
                        sourceComponent: WifiPassword {
                            onSubmitted: password => {
                                network.modelData.connectWithPsk(password);
                                win.pskFor = null;
                            }
                            onCanceled: win.pskFor = null
                        }
                    }
                }
            }

            Repeater {
                model: (win.page === "bluetooth" && Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled)
                     ? Bluetooth.devices : null
                delegate: Row {
                    required property BluetoothDevice modelData
                    label: modelData ? "   " + (modelData.name || modelData.deviceName || modelData.address) : ""
                    detail: !modelData ? ""
                          : modelData.pairing ? "pairing…"
                          : modelData.state === BluetoothDeviceState.Connecting ? "connecting…"
                          : modelData.state === BluetoothDeviceState.Disconnecting ? "disconnecting…"
                          : modelData.connected ? "connected"
                          : modelData.paired ? "paired" : "available"
                    highlight: modelData?.connected ?? false
                    onClicked: ShellState.toggleBluetoothDevice(modelData)
                }
            }
            Text {
                visible: win.page === "bluetooth" && Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled
                      && (!Bluetooth.devices || Bluetooth.devices.values.length === 0)
                Layout.fillWidth: true
                Layout.margins: Theme.pad
                text: "searching…"
                color: Theme.textDim
                font.family: Theme.font; font.pixelSize: Theme.fontSize - 1
            }

            Text {
                visible: win.page === "audio"
                Layout.fillWidth: true
                Layout.leftMargin: Theme.pad
                Layout.topMargin: Theme.gap
                text: "Output"
                color: Theme.textDim
                font.family: Theme.font; font.pixelSize: Theme.fontSize - 2
            }
            Repeater {
                model: win.page === "audio" ? win.audioNodes(true) : null
                delegate: Row {
                    required property var modelData
                    readonly property bool sel: Pipewire.defaultAudioSink === modelData
                    label: (sel ? "  ●  " : "  ○  ") + win.audioLabel(modelData)
                    highlight: sel
                    onClicked: win.setAudioDevice(modelData, true)
                }
            }

            Text {
                visible: win.page === "audio" && win.audioNodes(false).length > 0
                Layout.fillWidth: true
                Layout.leftMargin: Theme.pad
                Layout.topMargin: Theme.gap
                text: "Input"
                color: Theme.textDim
                font.family: Theme.font; font.pixelSize: Theme.fontSize - 2
            }
            Repeater {
                model: win.page === "audio" ? win.audioNodes(false) : null
                delegate: Row {
                    required property var modelData
                    readonly property bool sel: Pipewire.defaultAudioSource === modelData
                    label: (sel ? "  ●  " : "  ○  ") + win.audioLabel(modelData)
                    highlight: sel
                    onClicked: win.setAudioDevice(modelData, false)
                }
            }
            Text {
                visible: win.page === "audio" && win.audioNodes(true).length === 0
                Layout.fillWidth: true
                Layout.margins: Theme.pad
                text: "No devices"
                color: Theme.textDim
                font.family: Theme.font; font.pixelSize: Theme.fontSize - 1
            }

            Repeater {
                model: win.page === "power"
                     ? [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance]
                     : null
                delegate: Row {
                    required property var modelData
                    readonly property bool sel: PowerProfiles.profile === modelData
                    readonly property bool avail: modelData !== PowerProfile.Performance
                                               || PowerProfiles.hasPerformanceProfile
                    visible: avail
                    label: (sel ? "  ●  " : "  ○  ") + win.profileName(modelData)
                    highlight: sel
                    onClicked: PowerProfiles.profile = modelData
                }
            }
            Text {
                visible: win.page === "power" && PowerProfiles.degradationReason !== 0
                Layout.fillWidth: true
                Layout.margins: Theme.pad
                text: "performance unavailable (thermal or lap detection)"
                color: Theme.textDim
                font.family: Theme.font; font.pixelSize: Theme.fontSize - 2
                wrapMode: Text.WordWrap
            }

            RowLayout {
                visible: win.page === ""
                Layout.fillWidth: true
                spacing: Theme.pad
                Text {
                    text: win.sink && win.sink.audio && win.sink.audio.muted ? "󰝟" : "󰕾"
                    color: Theme.text; font.family: Theme.font; font.pixelSize: Theme.fontSize + 4
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: if (win.sink && win.sink.audio) win.sink.audio.muted = !win.sink.audio.muted
                    }
                }
                Slider {
                    Layout.fillWidth: true
                    value: win.sink && win.sink.audio ? win.sink.audio.volume : 0
                    onMoved: (v) => { if (win.sink && win.sink.audio) win.sink.audio.volume = v; }
                }
                Text {
                    text: (win.sink && win.sink.audio ? Math.round(win.sink.audio.volume * 100) : 0) + "%"
                    color: Theme.textDim; font.family: Theme.font; font.pixelSize: Theme.fontSize - 1
                }
            }

            RowLayout {
                visible: win.page === "" && win.source !== null
                Layout.fillWidth: true
                spacing: Theme.pad
                Text {
                    text: win.source && win.source.audio && win.source.audio.muted ? "󰍭" : "󰍬"
                    color: Theme.text; font.family: Theme.font; font.pixelSize: Theme.fontSize + 4
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: if (win.source && win.source.audio) win.source.audio.muted = !win.source.audio.muted
                    }
                }
                Slider {
                    Layout.fillWidth: true
                    value: win.source && win.source.audio ? win.source.audio.volume : 0
                    onMoved: (v) => { if (win.source && win.source.audio) win.source.audio.volume = v; }
                }
                Text {
                    text: (win.source && win.source.audio ? Math.round(win.source.audio.volume * 100) : 0) + "%"
                    color: Theme.textDim; font.family: Theme.font; font.pixelSize: Theme.fontSize - 1
                }
            }

            RowLayout {
                visible: win.page === "" && Brightness.available
                Layout.fillWidth: true
                spacing: Theme.pad
                Text { text: "󰃠"; color: Theme.text; font.family: Theme.font; font.pixelSize: Theme.fontSize + 4 }
                Slider {
                    Layout.fillWidth: true
                    value: Brightness.percent
                    onMoved: (v) => Brightness.set(v)
                }
                Text {
                    text: Math.round(Brightness.percent * 100) + "%"
                    color: Theme.textDim; font.family: Theme.font; font.pixelSize: Theme.fontSize - 1
                }
            }

            Row {
                visible: win.page === ""
                label: "Audio"
                detail: win.audioLabel(win.sink) + "   ›"
                onClicked: ShellState.controlPage = "audio"
            }

            Rectangle { visible: win.page === ""; Layout.fillWidth: true; height: 1; color: Theme.surface }

            Row {
                visible: win.page === ""
                label: "Wi-Fi"
                detail: (!Networking.wifiHardwareEnabled ? "no adapter"
                      : !Networking.wifiEnabled ? "off"
                      : (win.activeAp ? win.activeAp.name : "not connected")) + "   ›"
                highlight: Networking.wifiEnabled
                onClicked: ShellState.controlPage = "wifi"
            }
            Row {
                visible: win.page === ""
                label: "Bluetooth"
                detail: (Bluetooth.defaultAdapter ? (Bluetooth.defaultAdapter.enabled ? "on" : "off") : "no adapter") + "   ›"
                highlight: Bluetooth.defaultAdapter && Bluetooth.defaultAdapter.enabled
                onClicked: ShellState.controlPage = "bluetooth"
            }

            Rectangle { visible: win.page === "" && win.player !== null; Layout.fillWidth: true; height: 1; color: Theme.surface }
            ColumnLayout {
                visible: win.page === "" && win.player !== null
                Layout.fillWidth: true
                spacing: 2
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: win.player ? (win.player.trackTitle || "") : ""
                    color: Theme.text; font.family: Theme.font; font.pixelSize: Theme.fontSize
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: win.player ? (win.player.trackArtist || "") : ""
                    color: Theme.textDim; font.family: Theme.font; font.pixelSize: Theme.fontSize - 2
                    elide: Text.ElideRight
                }
                RowLayout {
                    id: mediaRow
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Theme.gap
                    Layout.bottomMargin: Theme.gap
                    spacing: Theme.pad * 1.8

                    property bool navigable: true
                    property bool navSelected: false
                    property int  navCol: 1
                    readonly property var actions: [["󰒮", "prev"], ["󰐊", "play"], ["󰒭", "next"]]
                    function navLeft()  { navCol = (navCol + actions.length - 1) % actions.length; }
                    function navRight() { navCol = (navCol + 1) % actions.length; }
                    function navActivate() { mediaRow.fire(actions[navCol][1]); }
                    function fire(what) {
                        if (what === "prev") Media.prev();
                        else if (what === "next") Media.next();
                        else Media.toggle();
                    }

                    Repeater {
                        model: mediaRow.actions
                        delegate: Text {
                            required property var modelData
                            required property int index
                            readonly property bool sel: mediaRow.navSelected && mediaRow.navCol === index

                            text: modelData[1] !== "play" ? modelData[0]
                                : (win.player && win.player.isPlaying ? "󰏤" : modelData[0])
                            color: sel ? Theme.accent : Theme.text
                            font.family: Theme.font
                            font.pixelSize: modelData[1] === "play" ? Theme.fontSize + 18
                                                                    : Theme.fontSize + 12
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: mediaRow.fire(modelData[1])
                            }
                        }
                    }
                }
            }

            Rectangle { visible: win.page === ""; Layout.fillWidth: true; height: 1; color: Theme.surface }

            Row {
                visible: win.page === ""
                label: "Keep awake"
                hasToggle: true
                toggled: ShellState.keepAwake
                onSwitched: ShellState.keepAwake = !ShellState.keepAwake
            }
            Row {
                visible: win.page === ""
                label: "Power mode"
                detail: win.profileName(win.profile) + "   ›"
                onClicked: ShellState.controlPage = "power"
            }
            Row {
                visible: win.page === "" && win.battery && win.battery.isLaptopBattery
                label: "Battery"
                detail: win.battery ? Math.round(win.battery.percentage * 100) + "%" : ""
            }

            Rectangle { visible: win.page === ""; Layout.fillWidth: true; height: 1; color: Theme.surface }

            RowLayout {
                id: powerRow
                visible: win.page === ""
                Layout.fillWidth: true
                spacing: Theme.gap

                property bool navigable: true
                property bool navSelected: false
                property int  navCol: 0
                readonly property var actions: [["󰌾", "loginctl lock-session"],
                                               ["󰤄", "loginctl lock-session && systemctl suspend"],
                                               ["󰜉", "systemctl reboot"],
                                               ["󰐥", "systemctl poweroff"]]
                function navLeft()  { navCol = (navCol + actions.length - 1) % actions.length; }
                function navRight() { navCol = (navCol + 1) % actions.length; }
                function navActivate() { win.run(actions[navCol][1]); }

                Repeater {
                    model: powerRow.actions
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        readonly property bool sel: powerRow.navSelected && powerRow.navCol === index
                        Layout.fillWidth: true
                        implicitHeight: 38
                        radius: Theme.radius
                        color: sel || pma.containsMouse ? Theme.surface : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: modelData[0]
                            color: sel || pma.containsMouse ? Theme.urgent : Theme.text
                            font.family: Theme.font; font.pixelSize: Theme.fontSize + 5
                        }
                        MouseArea {
                            id: pma
                            anchors.fill: parent; hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.run(modelData[1])
                        }
                    }
                }
            }
        }
    }
}
