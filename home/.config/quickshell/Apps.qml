pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var entries: {
        const byId = Object.create(null);
        for (const e of DesktopEntries.applications.values) byId[e.id] = e;
        return byId;
    }

    function appClass(t) {
        if (!t) return "";
        const o = t.lastIpcObject;
        if (o) {
            if (o.class && o.class !== "") return o.class;
            if (o.initialClass && o.initialClass !== "") return o.initialClass;
        }
        if (t.wayland && t.wayland.appId && t.wayland.appId !== "") return t.wayland.appId;
        return "";
    }

    function iconCandidates(cls) {
        if (!cls) return [];
        const out = [];
        const e = DesktopEntries.heuristicLookup(cls);
        if (e && e.icon) out.push(e.icon);
        out.push(cls);
        out.push(cls.toLowerCase());
        const parts = cls.split(".");
        if (parts.length > 1) {
            out.push(parts[parts.length - 1]);
            out.push(parts[parts.length - 1].toLowerCase());
        }
        return out;
    }

    function appIcon(t) {
        for (const c of root.iconCandidates(root.appClass(t))) {
            const p = Quickshell.iconPath(c, true);
            if (p !== "") return p;
        }
        return Quickshell.iconPath("application-x-executable", true);
    }

    function appName(t) {
        const cls = root.appClass(t);
        if (cls) {
            const e = DesktopEntries.heuristicLookup(cls);
            if (e && e.name) return e.name;
            const parts = cls.split(".");
            return parts.length > 2 ? parts[parts.length - 2] : cls;
        }
        const ttl = t && t.title ? String(t.title) : "";
        return ttl !== "" ? ttl.slice(0, 14) : "app";
    }

    function entryFor(t) {
        const cls = root.appClass(t);
        return cls ? DesktopEntries.heuristicLookup(cls) : null;
    }

    function entryIcon(e) {
        if (!e || !e.icon) return "";
        if (e.icon.startsWith("/")) return "file://" + e.icon;
        return Quickshell.iconPath(e.icon, true);
    }

    function launch(e, newWindow = false) {
        if (!e) return;
        const cmd = newWindow && e.id === "ned" ? ["ned", "-c"] : Array.from(e.command);
        Quickshell.execDetached(e.runInTerminal ? [Quickshell.env("TERMINAL") || "ghostty", "-e"].concat(cmd) : cmd);
    }

    readonly property var pinned: Array.from(pins.pinned)
    function isPinned(id) { return root.pinned.indexOf(id) >= 0; }
    function togglePin(id) {
        pins.pinned = root.isPinned(id) ? root.pinned.filter(x => x !== id) : root.pinned.concat([id]);
    }
    function movePin(id, to) {
        const l = root.pinned.filter(x => x !== id);
        l.splice(to, 0, id);
        pins.pinned = l;
    }

    FileView {
        path: Quickshell.statePath("dock.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: Qt.callLater(() => {
            if (pins.version >= 1) return;
            // Migrate only the original default pins.
            const p = pins.pinned;
            if (p.length === 3 && p[0] === "emacs" && p[1] === "com.mitchellh.ghostty" && p[2] === "zen")
                pins.pinned = ["ned", p[1], p[2]];
            pins.version = 1;
        })
        onAdapterUpdated: Qt.callLater(writeAdapter)
        onLoadFailed: (err) => {
            if (err !== FileViewError.FileNotFound) return;
            pins.version = 1;
            Qt.callLater(writeAdapter);
        }

        JsonAdapter {
            id: pins
            property int version: 0
            property list<string> pinned: ["ned", "com.mitchellh.ghostty", "zen"]
        }
    }
}
