import QtQuick
import qs

MouseArea {
    id: root
    required property Flickable view

    acceptedButtons: Qt.NoButton
    property bool smoothScroll: false
    property real velocity: 0
    property double lastTime: 0

    function resetVelocity() {
        root.velocity = 0;
        root.lastTime = 0;
    }

    function reset() {
        root.resetVelocity();
        motion.stop();
    }
    onEnabledChanged: if (!enabled) reset()

    // Accumulate input independently of rendering. Sparse events still produce
    // motion every frame, and a direction change immediately drops the old tail.
    FrameAnimation {
        id: motion
        property real previousY: 0
        property real targetY: 0
        property real response: 0.014
        onTriggered: {
            const remaining = targetY - root.view.contentY;
            if (Math.abs(remaining) < 0.5) {
                root.view.contentY = targetY;
                stop();
                return;
            }
            // Split each new delta over two frames to avoid alternating long
            // and short steps when input arrives at half the display rate.
            const midpoint = (previousY + targetY) / 2;
            previousY = targetY;
            const dt = Math.min(frameTime || 1 / 60, 0.05);
            root.view.contentY += (midpoint - root.view.contentY) * (1 - Math.exp(-dt / response));
        }
    }

    onWheel: (e) => {
        const now = Date.now();
        const dt = now - root.lastTime;
        const pixels = e.pixelDelta;
        const angle = e.angleDelta;
        const end = e.phase === Qt.ScrollEnd ||
                    (!pixels.x && !pixels.y && !angle.x && !angle.y && e.phase !== Qt.ScrollBegin);
        if (end) {
            if (dt < 100 && Math.abs(root.velocity) > 200) {
                motion.stop();
                root.view.flick(0, root.velocity);
            }
            root.resetVelocity();
            return;
        }
        if (e.phase === Qt.ScrollBegin) {
            root.reset();
            if (root.view.flicking) root.view.cancelFlick();
        }
        const touchpad = pixels.y !== 0;
        const dy = touchpad ? pixels.y * Theme.scrollSpeed : angle.y / 120 * 72;
        if (!dy) return;
        if (root.view.flicking) root.view.cancelFlick();

        // Only synthesize inertia for a stream of pixel deltas without native momentum.
        if (touchpad && e.phase !== Qt.ScrollMomentum) {
            if (root.lastTime && dt < 100 && root.velocity * dy >= 0) {
                const v = dy * 1000 / Math.max(8, dt);
                root.velocity = root.velocity * 0.6 + v * 0.4;
            } else {
                root.velocity = 0;
            }
            root.lastTime = now;
        } else {
            root.resetVelocity();
        }

        const top = root.view.originY;
        const bottom = top + Math.max(0, root.view.contentHeight - root.view.height);
        const y = root.view.contentY;
        const continuing = motion.running && (motion.targetY - y) * dy < 0;
        const target = Math.max(top, Math.min(bottom, (continuing ? motion.targetY : y) - dy));
        if (!root.smoothScroll) {
            root.view.contentY = target;
            return;
        }
        if (!continuing) motion.previousY = y;
        motion.targetY = target;
        motion.response = touchpad || e.phase === Qt.ScrollUpdate ? 0.014 : 0.043;
        motion.running = target !== y;
    }
}
