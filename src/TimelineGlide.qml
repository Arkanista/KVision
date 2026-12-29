import QtQuick 2.12

// Motion of the playback timeline: keeps gliding after a drag is let go, zooms in small steps
// instead of jumps, and moves on by itself while the playhead is held at an edge.
// Reports movement only; the timeline applies it.
Item {
    id: glide

    signal panned(real dx)                       // content moved by dx pixels
    signal zoomed(real factor, real anchorX)     // visible time multiplied by factor around anchorX
    signal settled()                             // gliding ended on its own

    readonly property bool moving: velocity !== 0
    property real edgeSpeed: 0                   // px per ms, set while the playhead is held at an edge

    property real velocity: 0                    // px per ms
    property real pendingZoom: 0                 // logarithm of the zoom still to be done
    property real zoomAnchorX: 0
    property var samples: []
    property real lastTickMs: 0

    readonly property real timeConstantMs: 325   // how quickly gliding slows down
    readonly property real minStartSpeed: 0.15
    readonly property real stopSpeed: 0.02
    readonly property real maxSpeed: 8

    function stop() {
        velocity = 0;
        pendingZoom = 0;
        samples = [];
    }

    function track(x) {
        var now = Date.now();
        samples.push({ "t": now, "x": x });
        while (samples.length > 2 && now - samples[0].t > 100) {
            samples.shift();
        }
    }

    // Finger or button lifted. Returns true when the timeline keeps gliding.
    function release() {
        var now = Date.now();
        var first = samples.length > 1 ? samples[0] : null;
        var last = samples.length > 1 ? samples[samples.length - 1] : null;
        samples = [];
        if (!first || now - last.t > 60 || last.t - first.t < 5) {
            return false; // held still before letting go
        }
        var v = (last.x - first.x) / (last.t - first.t);
        if (Math.abs(v) < minStartSpeed) {
            return false;
        }
        velocity = Math.max(-maxSpeed, Math.min(maxSpeed, v));
        return true;
    }

    function zoomBy(factor, anchorX) {
        zoomAnchorX = anchorX;
        pendingZoom += Math.log(factor);
    }

    function advance(dt) {
        if (edgeSpeed !== 0) {
            panned(edgeSpeed * dt);
        }
        if (velocity !== 0) {
            var decay = Math.exp(-dt / timeConstantMs);
            panned(velocity * timeConstantMs * (1 - decay));
            velocity *= decay;
            if (Math.abs(velocity) < stopSpeed) {
                velocity = 0;
                settled();
            }
        }
        if (pendingZoom !== 0) {
            var step = pendingZoom * (1 - Math.exp(-dt / 60));
            if (Math.abs(pendingZoom) < 0.004) {
                step = pendingZoom;
            }
            pendingZoom -= step;
            zoomed(Math.exp(step), zoomAnchorX);
        }
    }

    property real tick: 0
    onTickChanged: {
        var now = Date.now();
        var dt = Math.min(64, now - lastTickMs);
        lastTickMs = now;
        if (dt > 0) {
            advance(dt);
        }
    }

    NumberAnimation on tick {
        from: 0
        to: 1
        duration: 1000
        loops: Animation.Infinite
        running: glide.visible && (glide.velocity !== 0 || glide.pendingZoom !== 0 || glide.edgeSpeed !== 0)
        onStarted: glide.lastTickMs = Date.now()
    }
}
