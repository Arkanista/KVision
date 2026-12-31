import QtQml 2.12
import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import QtMultimedia 5.12
import Qt.labs.settings 1.0
import CCTV_Viewer.Multimedia 1.0
import CCTV_Viewer.Hikvision 1.0
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Themes 1.0
import Qt.labs.platform 1.1 as Platform
import QtGraphicalEffects 1.12

FocusScope {
    id: root

    Behavior on scale {
        enabled: typeof viewSettings !== "undefined" ? !viewSettings.disableViewportZoomAnimation : true
        NumberAnimation { duration: 100; easing.type: Easing.OutQuad }
    }
    Behavior on x {
        enabled: typeof viewSettings !== "undefined" ? !viewSettings.disableViewportZoomAnimation : true
        NumberAnimation { duration: 100; easing.type: Easing.OutQuad }
    }
    Behavior on y {
        enabled: typeof viewSettings !== "undefined" ? !viewSettings.disableViewportZoomAnimation : true
        NumberAnimation { duration: 100; easing.type: Easing.OutQuad }
    }

    property string color: "black"
    property bool isSubStream: false
    property bool isOneToOne: false
    property real oneToOneX: 0
    property real oneToOneY: 0

    onIsOneToOneChanged: {
        if (isOneToOne) {
            var videoW = 1280;
            var videoH = 720;
            if (isQuickPlayback && quickPlaybackPlayerLoader.item) {
                videoW = quickPlaybackPlayerLoader.item.videoWidth > 0 ? quickPlaybackPlayerLoader.item.videoWidth : 1280;
                videoH = quickPlaybackPlayerLoader.item.videoHeight > 0 ? quickPlaybackPlayerLoader.item.videoHeight : 720;
            } else if (useSdkLive && sdkLivePlayerLoader.item) {
                videoW = sdkLivePlayerLoader.item.videoWidth > 0 ? sdkLivePlayerLoader.item.videoWidth : 1280;
                videoH = sdkLivePlayerLoader.item.videoHeight > 0 ? sdkLivePlayerLoader.item.videoHeight : 720;
            } else if (isDemoViewport) {
                videoW = demoImage.sourceSize.width > 0 ? demoImage.sourceSize.width : 1280;
                videoH = demoImage.sourceSize.height > 0 ? demoImage.sourceSize.height : 720;
            } else {
                var activeOutput = activePlayerIndex === 1 ? videoOutput1 : videoOutput2;
                videoW = activeOutput.sourceRect.width > 0 ? activeOutput.sourceRect.width : 1280;
                videoH = activeOutput.sourceRect.height > 0 ? activeOutput.sourceRect.height : 720;
            }
            oneToOneX = Math.min(0, (videoContainer.width - videoW) / 2);
            oneToOneY = Math.min(0, (videoContainer.height - videoH) / 2);
        } else {
            oneToOneX = 0;
            oneToOneY = 0;
        }
    }

    property var avOptions: ({})
    property bool ignoreGlobalAVFormatOptions: false
    property string effectiveHwAccel: "none"
    property string _lastAppliedHwAccel: "none"
    Timer {
        id: hwSwitchTimer
        repeat: false
        property bool forceDowngrade: false
        onTriggered: {
            var doDowngrade = hwSwitchTimer.forceDowngrade;
            hwSwitchTimer.forceDowngrade = false;
            root.updateSource();
            var activePlayer = root.activePlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
            var inactivePlayer = root.activePlayerIndex === 1 ? qmlAvPlayer2 : qmlAvPlayer1;
            if (root.activeStreamUrl === "" || staggerStartTimer.running || String(inactivePlayer.source) !== "") {
                return;
            }
            if (doDowngrade) {
                if (!activePlayer.hwDecoding || root.useSdkLive || root.isDemoViewport || root.isQuickPlayback || root.pausedForArchive
                    || VideoDecoding.activeHwDecoders <= VideoDecoding.maxHwDecoders) {
                    return;
                }
                root.reload();
                return;
            }
            var wantHw = (root.effectiveHwAccel === "auto");
            if (wantHw === activePlayer.hwDecoding || root.useSdkLive || root.isDemoViewport || root.isQuickPlayback || root.pausedForArchive) {
                return;
            }
            if (wantHw && !VideoDecoding.canAllocateGpuSlot(root.isFullScreen)) {
                return;
            }
            root.reload();
        }
    }
    onEffectiveHwAccelChanged: {
        if (_lastAppliedHwAccel !== effectiveHwAccel) {
            _lastAppliedHwAccel = effectiveHwAccel;
            hwSwitchTimer.forceDowngrade = false;
            if (!root.useSdkLive && !root.isDemoViewport && !root.isQuickPlayback && !root.pausedForArchive
                && root.activeStreamUrl !== "" && (!root.isHikvision || hikPlayerSettings.useRealStreams)) {
                var wantHw = (root.effectiveHwAccel === "auto");
                var activePlayer = root.activePlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
                if (wantHw === activePlayer.hwDecoding) {
                    hwSwitchTimer.stop();
                    return;
                }
                if (wantHw) {
                    hwSwitchTimer.interval = root.isFullScreen ? 0 : Math.min(root.index * 45, 900);
                } else {
                    hwSwitchTimer.interval = root.isFullScreen ? 0 : Math.min(root.index * 30, 600);
                }
                hwSwitchTimer.restart();
            } else {
                hwSwitchTimer.stop();
            }
        }
    }
    function scheduleGpuUpgrade(delayMs) {
        if (root.effectiveHwAccel !== "auto" || root.activeHwDecoding
            || root.useSdkLive || root.isDemoViewport || root.isQuickPlayback || root.pausedForArchive
            || root.activeStreamUrl === "" || (root.isHikvision && !hikPlayerSettings.useRealStreams)) {
            return;
        }
        hwSwitchTimer.forceDowngrade = false;
        hwSwitchTimer.interval = Math.max(0, delayMs);
        hwSwitchTimer.restart();
    }
    function scheduleGpuDowngrade(delayMs) {
        if (!root.activeHwDecoding
            || root.useSdkLive || root.isDemoViewport || root.isQuickPlayback || root.pausedForArchive
            || root.activeStreamUrl === "" || (root.isHikvision && !hikPlayerSettings.useRealStreams)) {
            return;
        }
        hwSwitchTimer.forceDowngrade = true;
        hwSwitchTimer.interval = Math.max(0, delayMs);
        hwSwitchTimer.restart();
    }
    readonly property bool activeHwDecoding: {
        if (root.useSdkLive || root.isDemoViewport || root.isQuickPlayback) return false;
        if (root.isHikvision && typeof hikPlayerSettings !== "undefined" && !hikPlayerSettings.useRealStreams) return false;
        return root.activePlayerIndex === 1 ? qmlAvPlayer1.hwDecoding : qmlAvPlayer2.hwDecoding;
    }
    readonly property string activeDecoderName: {
        if (root.useSdkLive) return "PlayM4";
        if (root.isDemoViewport) return "Demo";
        if (root.isQuickPlayback) return "PlayM4";
        if (root.isHikvision && typeof hikPlayerSettings !== "undefined" && !hikPlayerSettings.useRealStreams) return "HikSDK";
        return root.activePlayerIndex === 1 ? qmlAvPlayer1.hwDecoderName : qmlAvPlayer2.hwDecoderName;
    }
    readonly property string activeVideoCodec: {
        if (root.useSdkLive || root.isDemoViewport || root.isQuickPlayback) return "";
        if (root.isHikvision && typeof hikPlayerSettings !== "undefined" && !hikPlayerSettings.useRealStreams) return "";
        return root.activePlayerIndex === 1 ? qmlAvPlayer1.videoCodecName : qmlAvPlayer2.videoCodecName;
    }
    readonly property real activeEstimatedVramMB: {
        if (root.useSdkLive || root.isDemoViewport || root.isQuickPlayback) return 0;
        if (root.isHikvision && typeof hikPlayerSettings !== "undefined" && !hikPlayerSettings.useRealStreams) return 0;
        return root.activePlayerIndex === 1 ? qmlAvPlayer1.estimatedVramMB : qmlAvPlayer2.estimatedVramMB;
    }
    readonly property int liveFps: {
        if (root.isQuickPlayback && quickPlaybackPlayerLoader.item) return quickPlaybackPlayerLoader.item.fps;
        if (root.useSdkLive && sdkLivePlayerLoader.item) return sdkLivePlayerLoader.item.fps;
        if (root.isDemoViewport) return 25;
        if (root.isHikvision) {
            if (typeof hikPlayerSettings !== "undefined" && hikPlayerSettings.useRealStreams) {
                return root.activePlayerIndex === 1 ? qmlAvPlayer1.fps : qmlAvPlayer2.fps;
            }
            return hikPlayer.fps;
        }
        return root.activePlayerIndex === 1 ? qmlAvPlayer1.fps : qmlAvPlayer2.fps;
    }
    readonly property string liveBitrateText: root.isDemoViewport ? (root.activeIsSubStream ? "420 kbps" : "1.85 Mbps") : bitrateTimer.bitrateText
    readonly property string liveQuality: root.isQuickPlayback ? "MAIN" : (root.activeIsSubStream ? "SUB" : "MAIN")
    readonly property string liveProtocol: {
        if (root.isDemoViewport) return "Demo";
        if (root.useSdkLive) return "HikSDK";
        if (root.isHikvision && typeof hikPlayerSettings !== "undefined" && !hikPlayerSettings.useRealStreams) return "HikSDK";
        if (!root.isHikvision && root.source.toString().indexOf("http") === 0) return "HTTP";
        return "RTSP";
    }
    readonly property string liveStreamState: {
        if (String(root.source || "").trim() === "") return "empty";
        if (root.pausedForArchive) return "paused";
        if (root.isQuickPlayback) return "quick_playback";
        if (root.isDemoViewport) return "flowing";
        if (root.useSdkLive) {
            if (sdkLivePlayerLoader.item && sdkLivePlayerLoader.item.videoWidth > 0 && root.liveFps > 0) return "flowing";
            if (sdkLivePlayerLoader.item && sdkLivePlayerLoader.item.timedOutNoFrame) return "error";
            return "connecting";
        }
        var p = root.activePlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
        if (p.framePresented && (p.status === MediaPlayer.Buffered || root.liveFps > 0)) return "flowing";
        if (p.status === MediaPlayer.InvalidMedia || p.status === MediaPlayer.EndOfMedia || p.status === MediaPlayer.NoMedia) return "error";
        return "connecting";
    }
    property int index: -1
    property bool isFullScreen: false
    property var layoutModel: null
    readonly property string activePerfProfile: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.generalSettings && rootWindow.generalSettings.performanceProfile)
        ? rootWindow.generalSettings.performanceProfile
        : ((typeof generalSettings !== "undefined" && generalSettings && generalSettings.performanceProfile) ? generalSettings.performanceProfile : "normal")
    readonly property int activeEcoMaxFps: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.generalSettings && rootWindow.generalSettings.ecoMaxFps > 0)
        ? rootWindow.generalSettings.ecoMaxFps
        : ((typeof generalSettings !== "undefined" && generalSettings && generalSettings.ecoMaxFps > 0) ? generalSettings.ecoMaxFps : 12)
    property int activeCameraCountHint: -1
    readonly property int layoutActiveCameraCount: {
        if (root.activeCameraCountHint >= 0) {
            return root.activeCameraCountHint;
        }
        var _c = root.layoutModel ? root.layoutModel.count : 0;
        void(_c);
        return (typeof rootWindow !== "undefined" && rootWindow && root.layoutModel && rootWindow.computeLayoutActiveCameraCount)
            ? rootWindow.computeLayoutActiveCameraCount(root.layoutModel)
            : 1;
    }
    readonly property bool isSingleCellLayout: !!(root.layoutModel && root.layoutModel.size
                                                  && root.layoutModel.size.width <= 1
                                                  && root.layoutModel.size.height <= 1)
    readonly property bool gridEcoActive: !root.isFullScreen && !root.isOneToOne && !root.isQuickPlayback && !root.isSingleCellLayout
    readonly property bool pausePresentationActive: {
        var pauseOpt = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.generalSettings)
            ? !!rootWindow.generalSettings.pauseRenderWhenMinimized
            : ((typeof generalSettings !== "undefined" && generalSettings) ? !!generalSettings.pauseRenderWhenMinimized : false);
        var isMin = (typeof rootWindow !== "undefined" && rootWindow)
            ? !!rootWindow.isEffectivelyMinimized
            : false;
        return pauseOpt && isMin;
    }

    property int loops: 1
    onLoopsChanged: {
        qmlAvPlayer1.loops = loops;
        qmlAvPlayer2.loops = loops;
    }
    
    property int activePlayerIndex: 1
    property string activeCameraId: ""
    property string activeStreamUrl: ""
    
    readonly property var playbackState: activePlayerIndex === 1 ? qmlAvPlayer1.playbackState : qmlAvPlayer2.playbackState
    readonly property var status: activePlayerIndex === 1 ? qmlAvPlayer1.status : qmlAvPlayer2.status
    readonly property bool activeIsSubStream: (isDemoViewport || useSdkLive) ? isSubStream : (activePlayerIndex === 1 ? qmlAvPlayer1.isSubStreamOfPlayer : qmlAvPlayer2.isSubStreamOfPlayer)
    property string source: ""
    
    readonly property bool isHikvision: String(source).indexOf("hikvision://") !== -1
    readonly property bool isDemoViewport: Context.isDemoMode && isHikvision && recorderIp !== ""
    readonly property url demoImageUrl: (isDemoViewport && Context.demoMediaRevision >= 0) ? Context.demoMediaUrl(recorderIp, channelId) : ""
    property string recorderIp: ""
    property int recorderPort: 8000
    property int sdkPort: 8000
    property int httpPort: 80
    property int rtspPort: 554
    property string rtspTransport: ""
    property bool isRemoteRecorder: false
    property bool recorderDisablePtz: false
    property bool cameraDisablePtz: false
    property bool rtspPortUnreachable: false
    property int reconnectAttempts: 0
    property int consecutiveSubStreamFailures: 0
    property bool subStreamEverPresented: false
    property bool relaxedProbeActive: false
    property string username: ""
    property string password: ""
    property int channelId: 1

    // Hikvision "Stream Encryption" verification code from the recorder settings.
    // When set, live view uses the SDK decoder (which can decrypt) instead of RTSP/FFmpeg.
    readonly property string recorderStreamKey: (isHikvision && recorderIp !== "" && typeof rootWindow !== "undefined" && rootWindow && rootWindow.getRecorderStreamKey) ? rootWindow.getRecorderStreamKey(recorderIp) : ""
    readonly property bool useSdkLive: isHikvision && recorderStreamKey !== "" && hikPlayerSettings.useRealStreams && !isDemoViewport
    onUseSdkLiveChanged: updateSource()

    // Settings -> Video fit: "stretch" (default, preserves legacy behavior), "fit" (black bars) or "fill" (crop).
    // Priority: per-viewport override > per-camera override (NvrCamerasWindow) > global setting.
    property string viewportVideoFillMode: ""
    readonly property string cameraVideoFillMode: (isHikvision && recorderIp !== "" && typeof rootWindow !== "undefined" && rootWindow && rootWindow.getRecorderCameraFillMode)
        ? rootWindow.getRecorderCameraFillMode(recorderIp, channelId) : ""
    readonly property string videoFillMode: viewportVideoFillMode !== ""
        ? viewportVideoFillMode
        : (cameraVideoFillMode !== ""
            ? cameraVideoFillMode
            : ((typeof generalSettings !== "undefined" && generalSettings && generalSettings.videoFillMode) ? generalSettings.videoFillMode : "stretch"))
    readonly property int videoOutputFillMode: videoFillMode === "fit" ? VideoOutput.PreserveAspectFit
                                             : (videoFillMode === "fill" ? VideoOutput.PreserveAspectCrop : VideoOutput.Stretch)

    // --- PTZ (pan/tilt/zoom) control, routed through the recorder via HikvisionManager.ptzMove ---
    readonly property bool canPtz: isHikvision && recorderIp !== "" && !isQuickPlayback && !pausedForArchive && !recorderDisablePtz && !cameraDisablePtz
    // Result of HikvisionISAPI.queryPtzCapability: 1 PTZ, 0 no PTZ, -1 unknown, -2 not probed yet.
    // Controls are hidden only when the recorder explicitly reports that the channel has no PTZ.
    property int ptzCapabilityState: -2
    readonly property bool ptzAvailable: canPtz && ptzCapabilityState !== 0
    property bool ptzMode: false
    property int ptzSpeed: 4          // SDK speed 1..7
    property int ptzActiveCommand: 0  // command currently moving, 0 = idle

    // Virtual PTZ state for Demo Mode (--demo) visual simulation
    property real demoPtzPan: 0.0     // -1.0 .. 1.0
    property real demoPtzTilt: 0.0    // -1.0 .. 1.0
    property real demoPtzZoom: 1.0    // 1.0 .. 4.0

    signal requestViewportFocus()

    function ptzStart(command) {
        if (!ptzAvailable) return;
        if (ptzActiveCommand !== 0 && ptzActiveCommand !== command) ptzStop();
        ptzActiveCommand = command;
        console.log("[PTZ] start cmd=" + command + " speed=" + ptzSpeed + " ch=" + channelId + " ip=" + recorderIp + (isDemoViewport ? " (demo)" : ""));
        if (!isDemoViewport) {
            HikvisionManager.ptzMove(recorderIp, sdkPort || recorderPort || 8000, username, password, channelId, command, false, ptzSpeed);
        }
    }

    function ptzStop() {
        if (ptzActiveCommand === 0) return;
        var cmd = ptzActiveCommand;
        ptzActiveCommand = 0;
        console.log("[PTZ] stop cmd=" + cmd + " ch=" + channelId + " ip=" + recorderIp + (isDemoViewport ? " (demo)" : ""));
        if (!isDemoViewport) {
            HikvisionManager.ptzMove(recorderIp, sdkPort || recorderPort || 8000, username, password, channelId, cmd, true, ptzSpeed);
        }
    }

    Timer {
        id: demoPtzTimer
        interval: 16
        repeat: true
        running: root.isDemoViewport && root.ptzAvailable && root.ptzActiveCommand !== 0
        onTriggered: {
            var step = 0.004 + root.ptzSpeed * 0.0045;
            var diag = 0.7071;
            switch (root.ptzActiveCommand) {
            case 21: // TILT_UP
                root.demoPtzTilt = Math.min(1.0, root.demoPtzTilt + step);
                break;
            case 22: // TILT_DOWN
                root.demoPtzTilt = Math.max(-1.0, root.demoPtzTilt - step);
                break;
            case 23: // PAN_LEFT
                root.demoPtzPan = Math.max(-1.0, root.demoPtzPan - step);
                break;
            case 24: // PAN_RIGHT
                root.demoPtzPan = Math.min(1.0, root.demoPtzPan + step);
                break;
            case 25: // UP_LEFT
                root.demoPtzPan = Math.max(-1.0, root.demoPtzPan - step * diag);
                root.demoPtzTilt = Math.min(1.0, root.demoPtzTilt + step * diag);
                break;
            case 26: // UP_RIGHT
                root.demoPtzPan = Math.min(1.0, root.demoPtzPan + step * diag);
                root.demoPtzTilt = Math.min(1.0, root.demoPtzTilt + step * diag);
                break;
            case 27: // DOWN_LEFT
                root.demoPtzPan = Math.max(-1.0, root.demoPtzPan - step * diag);
                root.demoPtzTilt = Math.max(-1.0, root.demoPtzTilt - step * diag);
                break;
            case 28: // DOWN_RIGHT
                root.demoPtzPan = Math.min(1.0, root.demoPtzPan + step * diag);
                root.demoPtzTilt = Math.max(-1.0, root.demoPtzTilt - step * diag);
                break;
            case 11: // ZOOM_IN
                root.demoPtzZoom = Math.min(4.0, root.demoPtzZoom + step * 1.4);
                break;
            case 12: // ZOOM_OUT
                root.demoPtzZoom = Math.max(1.0, root.demoPtzZoom - step * 1.4);
                break;
            }
        }
    }

    onIsFullScreenChanged: {
        ptzStop();
        if (root.isFullScreen) {
            Qt.callLater(function() {
                if (!root.isFullScreen || root.effectiveHwAccel !== "auto" || root.activeHwDecoding
                    || !VideoDecoding.canAllocateGpuSlot(true)
                    || root.useSdkLive || root.isDemoViewport || root.isQuickPlayback || root.pausedForArchive
                    || root.activeStreamUrl === "" || (root.isHikvision && !hikPlayerSettings.useRealStreams)) {
                    return;
                }
                var inactivePlayer = root.activePlayerIndex === 1 ? qmlAvPlayer2 : qmlAvPlayer1;
                if (String(inactivePlayer.source) === "") {
                    inactivePlayer.muted = true;
                    inactivePlayer.hwAccelPriority = true;
                    inactivePlayer.isSubStreamOfPlayer = root.isSubStream;
                    inactivePlayer.source = root.activeStreamUrl;
                    inactivePlayer.play();
                }
            });
        }
    }
    onPtzAvailableChanged: if (!ptzAvailable) { ptzStop(); ptzMode = false; }

    function refreshPtzCapability() {
        if (!canPtz) {
            ptzCapabilityState = -2;
            return;
        }
        ptzCapabilityState = HikvisionISAPI.ptzCapability(recorderIp, channelId, httpPort || 80);
        if (ptzCapabilityState === -2) {
            HikvisionISAPI.queryPtzCapability({
                "ip": recorderIp,
                "httpPort": httpPort || 80,
                "username": username,
                "password": password,
                "remoteRecorder": isRemoteRecorder
            }, channelId);
        }
    }
    onCanPtzChanged: Qt.callLater(refreshPtzCapability)
    onRecorderIpChanged: Qt.callLater(refreshPtzCapability)
    onChannelIdChanged: Qt.callLater(refreshPtzCapability)
    onHttpPortChanged: Qt.callLater(refreshPtzCapability)

    Connections {
        target: HikvisionISAPI
        function onPtzCapabilityReady(readyIp, readyChannelId, state) {
            if (root.canPtz && readyChannelId === root.channelId && readyIp === root.recorderIp) {
                root.ptzCapabilityState = HikvisionISAPI.ptzCapability(root.recorderIp, root.channelId, root.httpPort || 80);
            }
        }
    }

    property bool isZoomed: false
    property bool isZoomSelectionMode: false
    property real zoomX: 0
    property real zoomY: 0
    property real zoomWidth: 1
    property real zoomHeight: 1

    property bool isQuickPlayback: false
    readonly property bool quickPlaybackScrubPreview: !(typeof rootWindow !== "undefined" && rootWindow && rootWindow.generalSettings)
                                                      || rootWindow.generalSettings.playbackScrubPreview
    property var quickPlaybackActivationTime: null
    property int quickPlaybackOffset: 1740
    property bool quickPlaybackSearchDone: false
    property bool quickPlaybackWideRetryDone: false
    property bool quickPlaybackClockReady: false
    property bool quickPlaybackInitialStarted: false
    property double quickPlaybackLastPlayedUiMs: 0
    property int quickPlaybackSpeed: 1
    property bool isQuickPlaybackPaused: false
    property real qpBarBottomRatio: 0
    property bool qpTimeInputHasError: false
    property string qpTimeInputErrorText: ""
    property var quickPlaybackSegments: []
    property var quickPlaybackMotionSegments: []
    property bool qpShowMotionBar: true
    property string quickPlaybackMotionStatus: "idle"
    readonly property bool qpMotionUnavailable: (quickPlaybackMotionStatus === "disabled" || quickPlaybackMotionStatus === "unsupported")
    readonly property bool qpMotionFailed: (quickPlaybackMotionStatus === "failed")
    readonly property bool qpShowMotionLane: qpShowMotionBar && !qpMotionUnavailable && !qpMotionFailed && (quickPlaybackMotionStatus === "ok" || quickPlaybackMotionSegments.length > 0)
    property double quickPlaybackSearchStartMs: -1
    property double quickPlaybackMotionSearchStartMs: -1
    property var quickPlaybackRecorderInfo: null
    property var quickPlaybackSearchEndDate: null
    property bool pendingQuickPlaybackSeek: false
    property bool isRestoringLiveView: false
    property bool pausedForArchive: false

    onPausedForArchiveChanged: {
        if (pausedForArchive) {
            updateSource();
        } else {
            Qt.callLater(updateSource);
        }
    }

    Timer {
        id: restoringLiveViewTimer
        interval: 3000
        repeat: false
        onTriggered: root.isRestoringLiveView = false
    }

    Timer {
        id: seamlessSwitchTimer
        interval: 100
        repeat: false
        property int targetPlayerIndex: -1
        onTriggered: {
            if (targetPlayerIndex === -1 || targetPlayerIndex === activePlayerIndex) return;
            var player = targetPlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
            var oldPlayer = targetPlayerIndex === 1 ? qmlAvPlayer2 : qmlAvPlayer1;
            
            // Sanity check: Ensure target player is still healthy and matches activeStreamUrl
            if (String(player.source) !== activeStreamUrl || player.playbackState !== MediaPlayer.PlayingState) {
                console.log("[Player] Seamless switch aborted: Target player " + targetPlayerIndex + " is no longer valid or matches target URL.");
                return;
            }
            
            console.log("[Player] Seamless switch timer triggered: Switching activePlayerIndex from " + activePlayerIndex + " to " + targetPlayerIndex);
            seamlessSwitchTimeoutTimer.stop();
            
            oldPlayer.muted = true;
            player.muted = root.muted;
            activePlayerIndex = targetPlayerIndex;
            
            var targetIndex = targetPlayerIndex;
            Qt.callLater(function() {
                if (activePlayerIndex === targetIndex) {
                    console.log("[Player] Post-switch (timer): stopping and clearing old player source");
                    oldPlayer.source = "";
                    oldPlayer.isSubStreamOfPlayer = false;
                }
            });
        }
    }

    Timer {
        id: seamlessSwitchTimeoutTimer
        interval: 8000
        repeat: false
        onTriggered: {
            if (!root.visible || root.isQuickPlayback || root.pausedForArchive || root.activeStreamUrl === "") {
                return;
            }
            console.log("[Player] Seamless switch timed out waiting for first frame; releasing old stream and retrying target URL.");
            seamlessSwitchTimer.stop();
            qmlAvPlayer1.source = "";
            qmlAvPlayer1.isSubStreamOfPlayer = false;
            qmlAvPlayer2.source = "";
            qmlAvPlayer2.isSubStreamOfPlayer = false;
            activePlayerIndex = 1;
            if (!root.isRemoteRecorder && !root.rtspPortUnreachable) {
                root.relaxedProbeActive = true;
            }
            qmlAvPlayer1.hwAccelPriority = root.isFullScreen;
            qmlAvPlayer1.isSubStreamOfPlayer = root.isSubStream;
            qmlAvPlayer1.source = root.activeStreamUrl;
            qmlAvPlayer1.play();
        }
    }

    function scheduleAutoReconnect(overrideDelayMs) {
        if (activeStreamUrl === "" || root.isQuickPlayback || root.pausedForArchive || autoReconnectTimer.running) {
            return;
        }
        var backoffMs = (overrideDelayMs !== undefined && overrideDelayMs >= 0)
                      ? overrideDelayMs
                      : (root.isRemoteRecorder
                          ? Math.min(3000 * Math.pow(2, root.reconnectAttempts), 15000)
                          : 5000);
        autoReconnectTimer.interval = backoffMs;
        console.log("[Player] Stream lost connection. Starting auto-reconnect timer (" + backoffMs + " ms).");
        autoReconnectTimer.start();
    }

    Timer {
        id: staggerStartTimer
        interval: 200
        repeat: false
        property string pendingUrl: ""
        property bool pendingIsSub: false
        onTriggered: {
            if (!root.visible || root.isQuickPlayback || root.pausedForArchive || pendingUrl === "" || pendingUrl !== root.activeStreamUrl) {
                updateMessageText();
                return;
            }
            qmlAvPlayer1.hwAccelPriority = root.isFullScreen;
            qmlAvPlayer1.isSubStreamOfPlayer = pendingIsSub;
            qmlAvPlayer1.source = pendingUrl;
            qmlAvPlayer1.play();
            updateMessageText();
        }
    }

    Timer {
        id: autoReconnectTimer
        interval: 5000
        repeat: false
        onTriggered: {
            if (activeStreamUrl !== "" && !root.isQuickPlayback && !root.pausedForArchive) {
                var activePlayer = activePlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
                if (activePlayer.status === MediaPlayer.Loading || activePlayer.status === MediaPlayer.Loaded || activePlayer.status === MediaPlayer.Buffering || activePlayer.status === MediaPlayer.Buffered) {
                    console.log("[Player] Stream is already loading/loaded, skipping reconnect.");
                    return;
                }
                var inactivePlayer = activePlayerIndex === 1 ? qmlAvPlayer2 : qmlAvPlayer1;
                inactivePlayer.source = "";
                inactivePlayer.isSubStreamOfPlayer = false;
                root.reconnectAttempts = Math.min(root.reconnectAttempts + 1, 4);
                console.log("[Player] Auto-reconnecting stream: " + activeCameraId + " (attempt " + root.reconnectAttempts + ")");
                activePlayer.source = "";
                if (!root.isRemoteRecorder && !root.rtspPortUnreachable) {
                    root.relaxedProbeActive = true;
                }
                activePlayer.isSubStreamOfPlayer = root.isSubStream;
                activePlayer.source = activeStreamUrl;
                activePlayer.play();
            } else {
                stop();
            }
        }
    }

    function getDateKey(d) {
        if (!d) return "";
        return d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate();
    }

    function getQuickPlaybackPlayheadUiMs() {
        if (!root.quickPlaybackActivationTime) return -1;
        return root.quickPlaybackActivationTime.getTime() - (1800 - root.quickPlaybackOffset) * 1000;
    }

    function buildCurrentRecorderInfo() {
        return {
            "ip": root.recorderIp,
            "port": root.sdkPort || root.recorderPort || 8000,
            "sdkPort": root.sdkPort || root.recorderPort || 8000,
            "httpPort": root.httpPort || 80,
            "rtspPort": root.rtspPort || 554,
            "remoteRecorder": root.isRemoteRecorder,
            "username": root.username,
            "password": root.password
        };
    }

    function parseAndValidateQuickPlaybackTime(rawText) {
        if (!root.quickPlaybackActivationTime) {
            return { valid: false, error: qsTr("LNG_01202") };
        }
        var trimmed = String(rawText || "").trim();
        var match = /^(\d{1,2}):([0-5]\d):([0-5]\d)$/.exec(trimmed);
        if (!match) {
            return { valid: false, error: qsTr("LNG_01202") };
        }
        var hh = parseInt(match[1], 10);
        var mm = parseInt(match[2], 10);
        var ss = parseInt(match[3], 10);
        if (isNaN(hh) || hh < 0 || hh > 23) {
            return { valid: false, error: qsTr("LNG_01202") };
        }
        var windowEndMs = root.quickPlaybackActivationTime.getTime();
        var windowStartMs = windowEndMs - 1800000;
        var dStart = new Date(windowStartMs);
        var dEnd = new Date(windowEndMs);

        var candidate = new Date(dStart.getFullYear(), dStart.getMonth(), dStart.getDate(), hh, mm, ss, 0).getTime();
        if (candidate < windowStartMs || candidate > windowEndMs) {
            var alt = new Date(dEnd.getFullYear(), dEnd.getMonth(), dEnd.getDate(), hh, mm, ss, 0).getTime();
            if (alt >= windowStartMs && alt <= windowEndMs) {
                candidate = alt;
            } else {
                return {
                    valid: false,
                    error: qsTr("LNG_01203").arg(root.formatTime(dStart)).arg(root.formatTime(dEnd))
                };
            }
        }
        return {
            valid: true,
            uiTimeMs: candidate,
            offsetSec: Math.max(0, Math.min(1800, Math.round((candidate - windowStartMs) / 1000)))
        };
    }

    function seekQuickPlaybackToTimeText(rawText) {
        var parsed = parseAndValidateQuickPlaybackTime(rawText);
        if (!parsed.valid) {
            root.qpTimeInputHasError = true;
            root.qpTimeInputErrorText = parsed.error;
            return false;
        }
        root.pendingQuickPlaybackSeek = false;
        root.qpTimeInputHasError = false;
        root.qpTimeInputErrorText = "";
        root.quickPlaybackOffset = parsed.offsetSec;
        root.startQuickPlaybackAtUiTime(parsed.uiTimeMs);
        return true;
    }

    function formatTime(date) {
        if (!date) return "--:--:--";
        return Qt.formatTime(date, "HH:mm:ss");
    }

    function formatRelativeTime(offsetSeconds) {
        var diff = 1800 - offsetSeconds;
        if (diff === 0) return "now";
        var m = Math.floor(diff / 60);
        var s = diff % 60;
        return "-" + (m < 10 ? "0" + m : m) + ":" + (s < 10 ? "0" + s : s);
    }

    function requestQuickPlaybackMotionSearch() {
        if (!isQuickPlayback || !quickPlaybackRecorderInfo || !quickPlaybackActivationTime) return;
        var clockOff = getQuickPlaybackClockOffsetMs();
        var mStart = new Date(quickPlaybackActivationTime.getTime() - clockOff - 40 * 60000);
        var mEnd = new Date(quickPlaybackActivationTime.getTime() - clockOff + 15 * 60000);
        quickPlaybackMotionSearchStartMs = mStart.getTime();
        quickPlaybackSearchEndDate = mEnd;
        quickPlaybackMotionStatus = "loading";
        HikvisionISAPI.searchMotionEvents(quickPlaybackRecorderInfo, channelId, mStart, mEnd);
    }

    function updateQuickPlaybackSegments() {
        if (!isQuickPlayback || !quickPlaybackActivationTime || !rootWindow) return;
        var dateKey = getDateKey(quickPlaybackActivationTime);
        var cacheKey = recorderIp + "_" + channelId + "_" + dateKey;
        var segments = rootWindow.playbackSegmentsCache[cacheKey];
        if (segments) {
            quickPlaybackSegments = segments;
        } else {
            quickPlaybackSegments = [];
        }
    }

    function getQuickPlaybackStartOffsetSeconds() {
        var sec = 120;
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.generalSettings &&
            rootWindow.generalSettings.playbackOffsetSeconds !== undefined) {
            sec = rootWindow.generalSettings.playbackOffsetSeconds;
        }
        return Math.max(0, Math.min(1800, sec));
    }

    function getQuickPlaybackClockOffsetMs() {
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.recorderClockOffsetCache &&
            rootWindow.recorderClockOffsetCache[root.recorderIp] !== undefined) {
            var val = Number(rootWindow.recorderClockOffsetCache[root.recorderIp]);
            return isNaN(val) ? 0 : val;
        }
        return 0;
    }

    function startQuickPlaybackAtUiTime(uiTimeMs) {
        if (!quickPlaybackPlayerLoader.item) return;
        var nvrTimeMs = uiTimeMs - getQuickPlaybackClockOffsetMs();
        quickPlaybackInitialStarted = true;
        quickPlaybackLastPlayedUiMs = uiTimeMs;
        quickPlaybackPlayerLoader.item.scrubbingGap = false;
        quickPlaybackPlayerLoader.item.playAtTime(new Date(nvrTimeMs));
        if (root.quickPlaybackSpeed !== 1) {
            quickPlaybackPlayerLoader.item.setPlaybackSpeed(root.quickPlaybackSpeed);
        }
        if (root.isQuickPlaybackPaused) {
            quickPlaybackPlayerLoader.item.pause();
        }
    }

    function quickPlaybackRecordedAt(uiTimeMs) {
        if (!root.quickPlaybackSearchDone) {
            return undefined;
        }
        var offsetMs = getQuickPlaybackClockOffsetMs();
        for (var i = 0; i < root.quickPlaybackSegments.length; i++) {
            var seg = root.quickPlaybackSegments[i];
            if (seg && uiTimeMs >= seg.startTime + offsetMs - 5000 && uiTimeMs <= seg.endTime + offsetMs + 5000) {
                return true;
            }
        }
        return false;
    }

    function scrubQuickPlaybackToOffset(offsetSec) {
        if (!root.quickPlaybackScrubPreview || !root.quickPlaybackActivationTime || !quickPlaybackPlayerLoader.item) {
            return;
        }
        var uiTimeMs = root.quickPlaybackActivationTime.getTime() - (1800 - offsetSec) * 1000;
        var msPerPixel = (qpSlider.width > 0) ? (1800000 / qpSlider.width) : 3000;
        var toleranceMs = Math.max(2000, Math.round(msPerPixel * 4));
        var isGap = (quickPlaybackRecordedAt(uiTimeMs) === false);
        quickPlaybackPlayerLoader.item.scrubbingGap = isGap;
        if (isGap) {
            quickPlaybackPlayerLoader.item.scrubToGap();
        } else {
            quickPlaybackPlayerLoader.item.scrubTo(new Date(uiTimeMs - getQuickPlaybackClockOffsetMs()), toleranceMs);
        }
    }

    function tryAlignQuickPlaybackStart() {
        if (!root.isQuickPlayback || !root.quickPlaybackActivationTime) return;
        if (!root.quickPlaybackClockReady) return;

        var windowEnd = root.quickPlaybackActivationTime.getTime();
        var windowStart = windowEnd - 1800000;

        if (!root.quickPlaybackSearchDone) {
            if (!root.quickPlaybackInitialStarted && quickPlaybackPlayerLoader.item) {
                var initialUiMs = windowEnd - (1800 - root.quickPlaybackOffset) * 1000;
                startQuickPlaybackAtUiTime(initialUiMs);
            }
            return;
        }

        if (!root.pendingQuickPlaybackSeek) {
            if (!root.quickPlaybackInitialStarted && quickPlaybackPlayerLoader.item) {
                var sliderUiMs = windowStart + root.quickPlaybackOffset * 1000;
                startQuickPlaybackAtUiTime(sliderUiMs);
            }
            return;
        }

        root.pendingQuickPlaybackSeek = false;
        var clockOffsetMs = getQuickPlaybackClockOffsetMs();
        var startOffsetSec = getQuickPlaybackStartOffsetSeconds();
        var maxUiEndTime = 0;

        if (root.quickPlaybackSegments && root.quickPlaybackSegments.length > 0) {
            for (var i = 0; i < root.quickPlaybackSegments.length; i++) {
                var seg = root.quickPlaybackSegments[i];
                var segUiStart = seg.startTime + clockOffsetMs;
                var segUiEnd = seg.endTime + clockOffsetMs;
                if (segUiStart < windowEnd && segUiEnd > windowStart) {
                    var overlapEnd = Math.min(windowEnd, segUiEnd);
                    if (overlapEnd > maxUiEndTime) {
                        maxUiEndTime = overlapEnd;
                    }
                }
            }
        }

        if (maxUiEndTime > 0) {
            var targetUiPlayTime = Math.max(windowStart, maxUiEndTime - startOffsetSec * 1000);
            var newOffset = Math.max(0, Math.min(1800, Math.floor((targetUiPlayTime - windowStart) / 1000)));
            root.quickPlaybackOffset = newOffset;
            if (!root.quickPlaybackInitialStarted || Math.abs(targetUiPlayTime - root.quickPlaybackLastPlayedUiMs) > 3000) {
                console.log("[Player QML] Aligning quick playback UI time to:", new Date(targetUiPlayTime),
                            "offsetSec:", startOffsetSec, "clockOffsetMs:", clockOffsetMs);
                if (quickPlaybackPlayerLoader.item) {
                    startQuickPlaybackAtUiTime(targetUiPlayTime);
                }
            }
        } else {
            console.log("[Player QML] No overlapping segments found in the 30-minute window.");
            if (!root.quickPlaybackInitialStarted && quickPlaybackPlayerLoader.item) {
                startQuickPlaybackAtUiTime(windowStart + root.quickPlaybackOffset * 1000);
            }
        }
    }

    onIsQuickPlaybackChanged: {
        if (isQuickPlayback) {
            var startOffsetSec = getQuickPlaybackStartOffsetSeconds();
            quickPlaybackActivationTime = new Date();
            quickPlaybackOffset = 1800 - startOffsetSec;
            quickPlaybackSpeed = 1;
            isQuickPlaybackPaused = false;
            pendingQuickPlaybackSeek = true;
            quickPlaybackSearchDone = false;
            quickPlaybackWideRetryDone = false;
            quickPlaybackInitialStarted = false;
            quickPlaybackLastPlayedUiMs = 0;
            quickPlaybackClockReady = (typeof rootWindow !== "undefined" && rootWindow &&
                                       rootWindow.recorderClockOffsetCache &&
                                       rootWindow.recorderClockOffsetCache[root.recorderIp] !== undefined);
            
            var recorderInfoForCam = {
                "ip": recorderIp,
                "port": sdkPort || recorderPort || 8000,
                "sdkPort": sdkPort || recorderPort || 8000,
                "httpPort": httpPort || 80,
                "rtspPort": rtspPort || 554,
                "remoteRecorder": isRemoteRecorder,
                "username": username,
                "password": password
            };
            var knownClockOffsetMs = getQuickPlaybackClockOffsetMs();
            // Match v3.0.1 (-6h..+2h) so Hikvision ISAPI catches active long continuous recording chunks
            // whose start time precedes the 30-minute Quick Playback bar (motion search stays narrow).
            var start = new Date(quickPlaybackActivationTime.getTime() - knownClockOffsetMs - 6 * 3600000);
            var end = new Date(quickPlaybackActivationTime.getTime() - knownClockOffsetMs + 2 * 3600000);
            var motionStart = new Date(quickPlaybackActivationTime.getTime() - knownClockOffsetMs - 40 * 60000);
            var motionEnd = new Date(quickPlaybackActivationTime.getTime() - knownClockOffsetMs + 15 * 60000);
            quickPlaybackSearchStartMs = start.getTime();
            quickPlaybackMotionSegments = [];
            quickPlaybackMotionStatus = "idle";
            quickPlaybackMotionSearchStartMs = motionStart.getTime();
            quickPlaybackRecorderInfo = recorderInfoForCam;
            quickPlaybackSearchEndDate = motionEnd;
            
            updateQuickPlaybackSegments();
            HikvisionISAPI.queryRecorderClockOffset(recorderInfoForCam);
            HikvisionISAPI.searchRecordings(recorderInfoForCam, channelId, start, end);
            
            // Playback will start once clock offset / player loader are ready
            quickPlaybackTimer.start();
        } else {
            pendingQuickPlaybackSeek = false;
            quickPlaybackSearchDone = false;
            quickPlaybackWideRetryDone = false;
            quickPlaybackClockReady = false;
            quickPlaybackInitialStarted = false;
            quickPlaybackLastPlayedUiMs = 0;
            quickPlaybackSearchStartMs = -1;
            quickPlaybackMotionSegments = [];
            quickPlaybackMotionStatus = "idle";
            quickPlaybackMotionSearchStartMs = -1;
            quickPlaybackRecorderInfo = null;
            quickPlaybackSearchEndDate = null;
            qpBarBottomRatio = 0;
            qpTimeInputHasError = false;
            qpTimeInputErrorText = "";
            quickPlaybackTimer.stop();
            isRestoringLiveView = true;
            restoringLiveViewTimer.restart();
        }
        updateSource();
    }

    Connections {
        target: HikvisionISAPI
        function onRecorderClockOffsetReady(offsetRecorderIp, offsetMs, success) {
            if (root.isQuickPlayback && offsetRecorderIp === root.recorderIp) {
                if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.recorderClockOffsetCache) {
                    var updated = Object.assign({}, rootWindow.recorderClockOffsetCache);
                    if (success || updated[offsetRecorderIp] === undefined) {
                        updated[offsetRecorderIp] = offsetMs;
                        rootWindow.recorderClockOffsetCache = updated;
                    }
                }
                root.quickPlaybackClockReady = true;
                qpTimelineCanvas.requestPaint();
                root.tryAlignQuickPlaybackStart();
            }
        }
        function onSearchFinished(searchRecorderIp, searchChannelId, startTime, segments) {
            var sameIp = String(searchRecorderIp || "").trim().toLowerCase() === String(root.recorderIp || "").trim().toLowerCase();
            if (root.isQuickPlayback && sameIp && Number(searchChannelId) === Number(root.channelId) &&
                root.quickPlaybackSearchStartMs > 0 && Math.abs(new Date(startTime).getTime() - root.quickPlaybackSearchStartMs) < 2000) {
                var adjustedSegments = [];
                if (segments) {
                    for (var i = 0; i < segments.length; i++) {
                        var seg = segments[i];
                        var localOffsetMs = new Date(seg.startTime).getTimezoneOffset() * 60000;
                        adjustedSegments.push({
                            "startTime": seg.startTime + localOffsetMs,
                            "endTime": seg.endTime + localOffsetMs
                        });
                    }
                }
                
                if (adjustedSegments.length === 0 && !root.quickPlaybackWideRetryDone &&
                    root.quickPlaybackRecorderInfo && root.quickPlaybackActivationTime) {
                    // Fallback for very long continuous recording chunks (>6h): retry once with -24h..+2h
                    root.quickPlaybackWideRetryDone = true;
                    var retryClockOff = root.getQuickPlaybackClockOffsetMs();
                    var widerStart = new Date(root.quickPlaybackActivationTime.getTime() - retryClockOff - 24 * 3600000);
                    var widerEnd = new Date(root.quickPlaybackActivationTime.getTime() - retryClockOff + 2 * 3600000);
                    root.quickPlaybackSearchStartMs = widerStart.getTime();
                    console.log("[Player QML] Quick playback search returned 0 segments for ch", root.channelId,
                                "- retrying with widened -24h..+2h window.");
                    HikvisionISAPI.searchRecordings(root.quickPlaybackRecorderInfo, root.channelId, widerStart, widerEnd);
                    return;
                }

                root.quickPlaybackSegments = adjustedSegments;
                root.quickPlaybackSearchDone = true;

                if (adjustedSegments.length > 0 && root.quickPlaybackMotionSegments.length === 0 &&
                    root.quickPlaybackMotionStatus === "idle" &&
                    root.quickPlaybackRecorderInfo && root.quickPlaybackActivationTime) {
                    root.requestQuickPlaybackMotionSearch();
                }

                qpTimelineCanvas.requestPaint();
                root.tryAlignQuickPlaybackStart();
            }
        }
        function onSearchFailed(searchRecorderIp, searchChannelId, startTime, error) {
            var sameIp = String(searchRecorderIp || "").trim().toLowerCase() === String(root.recorderIp || "").trim().toLowerCase();
            if (root.isQuickPlayback && sameIp && Number(searchChannelId) === Number(root.channelId) &&
                root.quickPlaybackSearchStartMs > 0 && Math.abs(new Date(startTime).getTime() - root.quickPlaybackSearchStartMs) < 2000) {
                root.quickPlaybackSearchDone = true;
                qpTimelineCanvas.requestPaint();
                root.tryAlignQuickPlaybackStart();
            }
        }
        function onMotionSearchFinished(searchRecorderIp, searchChannelId, startTime, motionSegments, status) {
            var reqMs = new Date(startTime).getTime();
            var matchesMotionStart = (root.quickPlaybackMotionSearchStartMs > 0 && Math.abs(reqMs - root.quickPlaybackMotionSearchStartMs) < 2000);
            var matchesRecStart = (root.quickPlaybackSearchStartMs > 0 && Math.abs(reqMs - root.quickPlaybackSearchStartMs) < 2000);
            var sameIp = String(searchRecorderIp || "").trim().toLowerCase() === String(root.recorderIp || "").trim().toLowerCase();
            if (root.isQuickPlayback && sameIp && Number(searchChannelId) === Number(root.channelId) &&
                (matchesMotionStart || matchesRecStart)) {
                var resolvedStatus = String(status || "failed");
                root.quickPlaybackMotionStatus = resolvedStatus;
                if (resolvedStatus === "ok" && motionSegments) {
                    var adjustedMotion = [];
                    for (var i = 0; i < motionSegments.length; i++) {
                        var seg = motionSegments[i];
                        var localOffsetMs = new Date(seg.startTime).getTimezoneOffset() * 60000;
                        adjustedMotion.push({
                            "startTime": seg.startTime + localOffsetMs,
                            "endTime": seg.endTime + localOffsetMs
                        });
                    }
                    root.quickPlaybackMotionSegments = adjustedMotion;
                } else if (resolvedStatus !== "ok") {
                    root.quickPlaybackMotionSegments = [];
                }
                qpTimelineCanvas.requestPaint();
            }
        }
    }

    // Lookup names from the globally saved recorders JSON
    property string cameraNameInfo: {
        if (!isHikvision || !recorderIp) return "";
        try {
            var jsonStr = rootWindow.hikvisionRecordersJson;
            if (!jsonStr) return "";
            var recordersList = JSON.parse(jsonStr);
            for (var i = 0; i < recordersList.length; ++i) {
                var rec = recordersList[i];
                if (rec.ip === recorderIp) {
                    var recName = rec.name ? rec.name : rec.ip;
                    var camName = "";
                    if (rec.cameras) {
                        for (var j = 0; j < rec.cameras.length; ++j) {
                            if (parseInt(rec.cameras[j].channelId) === channelId) {
                                camName = rec.cameras[j].customName || rec.cameras[j].name || "";
                                break;
                            }
                        }
                    }
                    if (!camName) {
                        camName = "Camera " + channelId;
                    }
                    return recName + " Ch. " + channelId + " " + camName;
                }
            }
        } catch (e) {
            console.log("Error looking up camera names:", e);
        }
        return recorderIp + " Ch. " + channelId;
    }
    
    onSourceChanged: {
        ptzStop(); // stop any PTZ move on the previous camera before re-parsing the URI
        demoPtzPan = 0.0;
        demoPtzTilt = 0.0;
        demoPtzZoom = 1.0;
        parseUri(source);
        Qt.callLater(updateSource);
    }

    onIsSubStreamChanged: {
        Qt.callLater(updateSource);
    }

    // Shared Hikvision Settings to sync real/mock stream toggle in real-time
    Settings {
        id: hikPlayerSettings
        fileName: Context.config.fileName
        category: "Hikvision"
        property bool useRealStreams: true
        
        onUseRealStreamsChanged: {
            updateSource();
        }
    }

    function updateSource() {
        if (!root.visible || root.isQuickPlayback || root.pausedForArchive) {
            staggerStartTimer.stop();
            staggerStartTimer.pendingUrl = "";
            autoReconnectTimer.stop();
            seamlessSwitchTimer.stop();
            seamlessSwitchTimeoutTimer.stop();
            qmlAvPlayer1.source = "";
            qmlAvPlayer1.isSubStreamOfPlayer = false;
            qmlAvPlayer2.source = "";
            qmlAvPlayer2.isSubStreamOfPlayer = false;
            activeStreamUrl = "";
            activeCameraId = "";
            return;
        }

        var newUrl = "";
        var newCameraId = "";

        parseUri(source);

        if (root.isDemoViewport) {
            staggerStartTimer.stop();
            staggerStartTimer.pendingUrl = "";
            autoReconnectTimer.stop();
            seamlessSwitchTimer.stop();
            seamlessSwitchTimeoutTimer.stop();
            qmlAvPlayer1.source = "";
            qmlAvPlayer1.isSubStreamOfPlayer = false;
            qmlAvPlayer2.source = "";
            qmlAvPlayer2.isSubStreamOfPlayer = false;
            activeStreamUrl = "";
            activeCameraId = "";
            return;
        }

        if (root.useSdkLive) {
            // Encrypted recorder: RTSP would only show garbage, so the SDK live player
            // (sdkLivePlayerLoader) renders this viewport instead.
            staggerStartTimer.stop();
            staggerStartTimer.pendingUrl = "";
            autoReconnectTimer.stop();
            seamlessSwitchTimer.stop();
            seamlessSwitchTimeoutTimer.stop();
            qmlAvPlayer1.source = "";
            qmlAvPlayer1.isSubStreamOfPlayer = false;
            qmlAvPlayer2.source = "";
            qmlAvPlayer2.isSubStreamOfPlayer = false;
            activeStreamUrl = "";
            activeCameraId = "";
            return;
        }

        if (root.isQuickPlayback) {
            newUrl = "";
            newCameraId = "";
        } else if (!isHikvision) {
            newUrl = source;
            newCameraId = "viewport_" + root.index;
        } else {
            if (hikPlayerSettings.useRealStreams) {
                var streamSuffix = isSubStream ? "02" : "01";
                var rPort = rtspPort || 554;
                var creds = "";
                if (username) {
                    creds = encodeURIComponent(username) + (password ? (":" + encodeURIComponent(password)) : "") + "@";
                }
                newUrl = "rtsp://" + creds + recorderIp + ":" + rPort + "/Streaming/Channels/" + channelId + streamSuffix;
                newCameraId = recorderIp + "_" + channelId;
            }
        }

        if (newUrl === "") {
            staggerStartTimer.stop();
            staggerStartTimer.pendingUrl = "";
            autoReconnectTimer.stop();
            qmlAvPlayer1.source = "";
            qmlAvPlayer1.isSubStreamOfPlayer = false;
            qmlAvPlayer2.source = "";
            qmlAvPlayer2.isSubStreamOfPlayer = false;
            activeStreamUrl = "";
            activeCameraId = "";
            seamlessSwitchTimer.stop();
            seamlessSwitchTimeoutTimer.stop();
            return;
        }

        var activePlayer = activePlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
        var inactivePlayer = activePlayerIndex === 1 ? qmlAvPlayer2 : qmlAvPlayer1;

        if (activeStreamUrl === newUrl) {
            if (staggerStartTimer.running && staggerStartTimer.pendingUrl === newUrl) {
                return;
            }
            if (activePlayer.source === newUrl) {
                activePlayer.play();
            }
            return;
        }

        var isSameCamera = (newCameraId !== "" && newCameraId === activeCameraId && playbackState === MediaPlayer.PlayingState);

        if (isSameCamera) {
            staggerStartTimer.stop();
            staggerStartTimer.pendingUrl = "";
            if (String(activePlayer.source) === newUrl && activePlayer.playbackState === MediaPlayer.PlayingState) {
                console.log("[Player] Active player already playing target URL: " + newUrl + ". Cancelling pending quality switch.");
                seamlessSwitchTimer.stop();
                seamlessSwitchTimeoutTimer.stop();
                inactivePlayer.source = "";
                inactivePlayer.isSubStreamOfPlayer = false;
                activeStreamUrl = newUrl;
                return;
            }
            console.log("[Player] Seamless switch quality of camera " + newCameraId + " to URL: " + newUrl);
            inactivePlayer.muted = true; // Keep inactive player muted during loading
            inactivePlayer.hwAccelPriority = root.isFullScreen || activePlayer.hwDecoding;
            inactivePlayer.isSubStreamOfPlayer = root.isSubStream;
            inactivePlayer.source = newUrl;
            inactivePlayer.play();
            activeStreamUrl = newUrl;
            seamlessSwitchTimeoutTimer.restart();
        } else {
            console.log("[Player] Different camera: switching immediately to URL: " + newUrl);
            seamlessSwitchTimer.stop();
            seamlessSwitchTimeoutTimer.stop();
            staggerStartTimer.stop();
            autoReconnectTimer.stop();
            if (newCameraId !== activeCameraId) {
                root.reconnectAttempts = 0;
                root.consecutiveSubStreamFailures = 0;
                root.subStreamEverPresented = false;
                root.relaxedProbeActive = false;
                root.rtspPortUnreachable = false;
            }
            activePlayerIndex = 1;
            qmlAvPlayer2.source = "";
            qmlAvPlayer2.isSubStreamOfPlayer = false;
            activeStreamUrl = newUrl;
            activeCameraId = newCameraId;

            if (root.isRemoteRecorder && root.index > 0 && !root.isFullScreen) {
                qmlAvPlayer1.source = "";
                qmlAvPlayer1.isSubStreamOfPlayer = root.isSubStream;
                staggerStartTimer.pendingUrl = newUrl;
                staggerStartTimer.pendingIsSub = root.isSubStream;
                staggerStartTimer.interval = Math.min((root.index % 16) * 200, 3000);
                staggerStartTimer.start();
                updateMessageText();
            } else {
                staggerStartTimer.pendingUrl = "";
                qmlAvPlayer1.hwAccelPriority = root.isFullScreen;
                qmlAvPlayer1.isSubStreamOfPlayer = root.isSubStream;
                qmlAvPlayer1.source = newUrl;
                qmlAvPlayer1.play();
            }
        }
    }

    function checkSeamlessSwitch(playerIndex) {
        if (root.pausedForArchive || playerIndex === activePlayerIndex) {
            return;
        }
        
        var player = playerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
        if (String(player.source) !== activeStreamUrl) {
            console.log("[Player] checkSeamlessSwitch rejecting inactive player " + playerIndex + " due to source mismatch. Source: '" + player.source + "', Target: '" + activeStreamUrl + "'");
            return;
        }
        console.log("[Player] checkSeamlessSwitch checking inactive player " + playerIndex + " status: " + player.status + " hasVideo: " + player.hasVideo + " hasAudio: " + player.hasAudio + " framePresented: " + player.framePresented);
        if (player.playbackState === MediaPlayer.PlayingState && player.status === MediaPlayer.Buffered && player.hasVideo && player.framePresented) {
            if (seamlessSwitchTimer.running) {
                if (seamlessSwitchTimer.targetPlayerIndex === playerIndex) return;
                seamlessSwitchTimer.stop();
            }
            console.log("[Player] Inactive player " + playerIndex + " is ready. Starting 100ms seamless switch timer.");
            seamlessSwitchTimer.targetPlayerIndex = playerIndex;
            seamlessSwitchTimer.start();
        }
    }

    function handleFramePresented(playerIndex) {
        root.reconnectAttempts = 0;
        root.rtspPortUnreachable = false;
        var curSub = playerIndex === 1 ? qmlAvPlayer1.isSubStreamOfPlayer : qmlAvPlayer2.isSubStreamOfPlayer;
        if (curSub) {
            root.subStreamEverPresented = true;
            root.consecutiveSubStreamFailures = 0;
        }
        checkSeamlessSwitch(playerIndex);
    }

    function handlePlayerStatus(playerIndex, status) {
        if (status === MediaPlayer.InvalidMedia || status === MediaPlayer.EndOfMedia) {
            if (status === MediaPlayer.InvalidMedia && root.isHikvision && root.recorderIp !== "") {
                if (typeof HikvisionManager !== "undefined") {
                    HikvisionManager.checkRtspPortAsync(root.recorderIp, root.rtspPort || 554);
                }
                if (!root.subStreamEverPresented && !root.rtspPortUnreachable) {
                    var failedSub = playerIndex === 1 ? qmlAvPlayer1.isSubStreamOfPlayer : qmlAvPlayer2.isSubStreamOfPlayer;
                    if (failedSub) {
                        root.consecutiveSubStreamFailures += 1;
                    }
                }
            }
            if (playerIndex === activePlayerIndex) {
                scheduleAutoReconnect();
            }
        } else if (status === MediaPlayer.Loaded || status === MediaPlayer.Buffered) {
            if (playerIndex === activePlayerIndex) {
                autoReconnectTimer.stop();
            }
            root.rtspPortUnreachable = false;

            if (status === MediaPlayer.Loaded && root.isHikvision && typeof HikvisionManager !== "undefined" && HikvisionManager.isLogged(root.recorderIp)) {
                var isSub = playerIndex === 1 ? qmlAvPlayer1.isSubStreamOfPlayer : qmlAvPlayer2.isSubStreamOfPlayer;
                console.log("[Player] Stream Loaded. Requesting I-Frame on camera: " + root.channelId + " (sub=" + isSub + ")");
                HikvisionManager.forceIFrame(root.recorderIp, root.sdkPort || root.recorderPort || 8000, root.username, root.password, root.channelId, isSub);
            }
        }

        if (status === MediaPlayer.InvalidMedia) {
            root.mediaError(String(playerIndex === 1 ? qmlAvPlayer1.source : qmlAvPlayer2.source));
        }

        if (playerIndex === activePlayerIndex) {
            return;
        }

        var targetPlayer = playerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
        if (String(targetPlayer.source) !== activeStreamUrl) {
            return;
        }
        
        if (status === MediaPlayer.Buffered) {
            checkSeamlessSwitch(playerIndex);
        }
        else if (status === MediaPlayer.InvalidMedia || status === MediaPlayer.EndOfMedia) {
            console.log("[Player] Seamless switch failed: Inactive player " + playerIndex + " failed to load. Releasing old stream and scheduling retry.");
            seamlessSwitchTimer.stop();
            seamlessSwitchTimeoutTimer.stop();
            var oldPlayer = playerIndex === 1 ? qmlAvPlayer2 : qmlAvPlayer1;
            oldPlayer.source = "";
            oldPlayer.isSubStreamOfPlayer = false;
            activePlayerIndex = playerIndex;
            scheduleAutoReconnect(root.reconnectAttempts === 0 ? 1500 : undefined);
        }
    }

    function updateMessageText() {
        if (staggerStartTimer.running) {
            message.text = qsTr("LNG_00199");
            return;
        }
        var activePlayer = activePlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
        switch (activePlayer.status) {
        case MediaPlayer.NoMedia:
            message.text = qsTr("LNG_00200");
            break;
        case MediaPlayer.Loading:
            message.text = qsTr("LNG_00199");
            break;
        case MediaPlayer.Loaded:
            message.text = qsTr("LNG_00198");
            break;
        case MediaPlayer.Stalled:
            message.text = qsTr("LNG_00197");
            break;
        case MediaPlayer.Buffering:
            message.text = qsTr("LNG_00196").arg(Math.round(activePlayer.bufferProgress * 100));
            break;
        case MediaPlayer.Buffered:
            message.text = "";
            root.isRestoringLiveView = false;
            break;
        case MediaPlayer.EndOfMedia:
            message.text = qsTr("LNG_00195");
            break;
        case MediaPlayer.InvalidMedia:
            if (root.isHikvision && root.rtspPortUnreachable) {
                message.text = qsTr("LNG_00581").arg(root.rtspPort || 554);
            } else {
                message.text = qsTr("LNG_00195");
            }
            break;
        default:
            message.text = "";
            break;
        }
    }

    property bool muted: false
    property double volume: 1.0
    readonly property bool hasAudio: (typeof generalSettings !== "undefined" && generalSettings.disableAudio) ? false : (activePlayerIndex === 1 ? qmlAvPlayer1.hasAudio : qmlAvPlayer2.hasAudio)

    onMutedChanged: {
        if (activePlayerIndex === 1) {
            qmlAvPlayer1.muted = muted;
            qmlAvPlayer2.muted = true;
        } else {
            qmlAvPlayer2.muted = muted;
            qmlAvPlayer1.muted = true;
        }
    }

    onVolumeChanged: {
        qmlAvPlayer1.volume = volume;
        qmlAvPlayer2.volume = volume;
    }

    onActivePlayerIndexChanged: {
        if (activePlayerIndex === 1) {
            qmlAvPlayer1.muted = muted;
            qmlAvPlayer2.muted = true;
        } else {
            qmlAvPlayer2.muted = muted;
            qmlAvPlayer1.muted = true;
        }
    }

    onVisibleChanged: {
        if (visible) {
            updateSource();
            if (!timer.running) {
                timer.start();
            }
        } else {
            timer.stop();
            hwSwitchTimer.stop();
            seamlessSwitchTimer.stop();
            seamlessSwitchTimeoutTimer.stop();
            staggerStartTimer.stop();
            staggerStartTimer.pendingUrl = "";
            autoReconnectTimer.stop();
            qmlAvPlayer1.autoPlay = false;
            qmlAvPlayer2.autoPlay = false;
            qmlAvPlayer1.source = "";
            qmlAvPlayer1.isSubStreamOfPlayer = false;
            qmlAvPlayer2.source = "";
            qmlAvPlayer2.isSubStreamOfPlayer = false;
            activeStreamUrl = "";
            activeCameraId = "";
        }
    }
    Component.onCompleted: {
        if (Qt.application.arguments.indexOf("--debug-memory") !== -1) {
            console.log("[MEM-TRACK] Created Player.qml component (index: " + index + ")");
        }
        if (visible) {
            timer.start();
        }
        updateSource();
    }

    function showSnapshotDialog(path) {
        localSnapshotSavedDialog.filePath = path;
        localSnapshotSavedDialog.open();
    }

    function captureRemoteFrame(callback, targetWidth, targetHeight) {
        if (!root.visible || videoContainer.width <= 4 || videoContainer.height <= 4
                || String(root.source || "").trim() === "" || root.pausedForArchive) {
            if (callback) callback(null);
            return false;
        }
        var maxW = (targetWidth && targetWidth > 0) ? targetWidth : 320;
        var maxH = (targetHeight && targetHeight > 0) ? targetHeight : 180;
        var ratio = videoContainer.width / videoContainer.height;
        var w = maxW;
        var h = Math.round(w / ratio);
        var capH = Math.round(maxH * 1.5);
        if (h > capH) {
            h = capH;
            w = Math.round(h * ratio);
        }
        w = Math.max(32, w);
        h = Math.max(32, h);
        var ok = videoContainer.grabToImage(function(result) {
            if (callback) callback(result ? result.image : null);
        }, Qt.size(w, h));
        if (!ok && callback) {
            callback(null);
        }
        return ok;
    }

    function takeSnapshot(forceHD) {
        var typeStr = root.isQuickPlayback ? "QUICK_PLAYBACK" : "LIVE";
        captureCurrentFrameAndNotify(typeStr);
    }

    function captureCurrentFrameAndNotify(typeStr) {
        var d = new Date();
        var dateStr = Qt.formatDateTime(d, "yyyy-MM-dd_HH-mm-ss");
        var activeOutput = null;
        var nativeWidth = 1920;
        var nativeHeight = 1080;
        var rawCamName = root.cameraNameInfo || "Camera";
        rawCamName = rawCamName.replace(/\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}/g, "");
        rawCamName = rawCamName.replace(/([0-9a-fA-F]{1,4}:){7,7}[0-9a-fA-F]{1,4}/g, "");
        rawCamName = rawCamName.trim().replace(/^[_-\s]+|[_-\s]+$/g, "");
        var camName = rawCamName.replace(/ /g, "_").replace(/[^a-zA-Z0-9_\-\.]/g, "");

        var path = "";
        if (typeof generalSettings !== "undefined" && generalSettings.snapshotPath !== "") {
            path = Context.sanitizePlatformPath(generalSettings.snapshotPath, Context.defaultPicturesPath());
        } else {
            path = Context.defaultPicturesPath();
        }
        Context.mkpath(path);
        path = path + "/" + camName + "_" + typeStr + "_" + dateStr + ".jpg";

        snapshotBadge.isSavingSnapshot = true;
        snapshotBadgeTimer.restart();

        if (root.isQuickPlayback && quickPlaybackPlayerLoader.item) {
            var saved = quickPlaybackPlayerLoader.item.saveCurrentFrame(path);
            if (saved) {
                console.log("Saved snapshot (" + typeStr + ") to", path);
                showSnapshotDialog(path);
            } else {
                console.log("Failed to save snapshot (" + typeStr + ") via C++ saveCurrentFrame");
            }
            return;
        }

        if (root.useSdkLive && sdkLivePlayerLoader.item) {
            var savedLive = sdkLivePlayerLoader.item.saveCurrentFrame(path);
            if (savedLive) {
                console.log("Saved snapshot (" + typeStr + ") to", path);
                showSnapshotDialog(path);
            } else {
                console.log("Failed to save snapshot (" + typeStr + ") via C++ saveCurrentFrame (SDK live)");
            }
            return;
        }

        if (root.isDemoViewport) {
            activeOutput = demoImage;
            nativeWidth = demoImage.sourceSize.width > 0 ? demoImage.sourceSize.width : 1280;
            nativeHeight = demoImage.sourceSize.height > 0 ? demoImage.sourceSize.height : 720;
        } else if (root.isHikvision && !hikPlayerSettings.useRealStreams) {
            activeOutput = hikPlayer;
        } else if (activePlayerIndex === 1) {
            activeOutput = videoOutput1;
            nativeWidth = videoOutput1.sourceRect.width > 0 ? videoOutput1.sourceRect.width : 1920;
            nativeHeight = videoOutput1.sourceRect.height > 0 ? videoOutput1.sourceRect.height : 1080;
        } else {
            activeOutput = videoOutput2;
            nativeWidth = videoOutput2.sourceRect.width > 0 ? videoOutput2.sourceRect.width : 1920;
            nativeHeight = videoOutput2.sourceRect.height > 0 ? videoOutput2.sourceRect.height : 1080;
        }

        activeOutput.grabToImage(function(result) {
            result.saveToFile(path);
            console.log("Saved snapshot (" + typeStr + ") to", path);
            showSnapshotDialog(path);
        }, Qt.size(nativeWidth, nativeHeight));
    }

    function openPlayback() {
        var recInfo = {
            "ip": root.recorderIp,
            "port": root.sdkPort || root.recorderPort || 8000,
            "sdkPort": root.sdkPort || root.recorderPort || 8000,
            "httpPort": root.httpPort || 80,
            "rtspPort": root.rtspPort || 554,
            "remoteRecorder": root.isRemoteRecorder,
            "username": root.username,
            "password": root.password
        };
        var camName = root.cameraNameInfo || ("Camera " + root.channelId);

        if (typeof rootWindow !== "undefined" && rootWindow) {
            rootWindow.openPlaybackWindow(recInfo, root.channelId, camName);
        }
    }

    Component.onDestruction: {
        ptzStop();
        if (Qt.application.arguments.indexOf("--debug-memory") !== -1) {
            console.log("[MEM-TRACK] Destroyed Player.qml component (index: " + index + ")");
        }
        timer.stop();
        hwSwitchTimer.stop();
        seamlessSwitchTimer.stop();
        seamlessSwitchTimeoutTimer.stop();
        staggerStartTimer.stop();
        staggerStartTimer.pendingUrl = "";
        autoReconnectTimer.stop();
        qmlAvPlayer1.autoPlay = false;
        qmlAvPlayer2.autoPlay = false;
        qmlAvPlayer1.source = "";
        qmlAvPlayer1.isSubStreamOfPlayer = false;
        qmlAvPlayer2.source = "";
        qmlAvPlayer2.isSubStreamOfPlayer = false;
        activeStreamUrl = "";
        activeCameraId = "";
    }

    signal mediaError(string errorSource)

    Timer {
        id: timer

        interval: 50

        onTriggered: {
            if (root.visible) {
                qmlAvPlayer1.autoPlay = true;
                qmlAvPlayer2.autoPlay = true;
            }
        }
    }

    Rectangle {
        color: root.color
        border.color: "#101010"
        anchors.fill: parent


        Item {
            id: videoContainer
            anchors.fill: parent
            clip: true

            // VideoOutput handles either regular RTSP or Hikvision RTSP Fallback
            VideoOutput {
                id: videoOutput1
                source: qmlAvPlayer1
                smooth: !(root.gridEcoActive && (root.activePerfProfile === "eco" || root.activePerfProfile === "ultra_eco"))
                x: root.isOneToOne ? root.oneToOneX : -root.zoomX * width
                y: root.isOneToOne ? root.oneToOneY : -root.zoomY * height
                width: root.isOneToOne ? (sourceRect.width > 0 ? sourceRect.width : parent.width) : (parent.width / Math.max(0.001, root.zoomWidth))
                height: root.isOneToOne ? (sourceRect.height > 0 ? sourceRect.height : parent.height) : (parent.height / Math.max(0.001, root.zoomHeight))
                fillMode: root.videoOutputFillMode
                visible: (!root.isHikvision || hikPlayerSettings.useRealStreams) && !root.isDemoViewport
                opacity: activePlayerIndex === 1 ? 1.0 : 0.0
                z: activePlayerIndex === 1 ? 2 : 1

                onSourceRectChanged: {
                    if (root.isOneToOne && root.activePlayerIndex === 1) {
                        root.oneToOneX = Math.min(0, (videoContainer.width - sourceRect.width) / 2);
                        root.oneToOneY = Math.min(0, (videoContainer.height - sourceRect.height) / 2);
                    }
                    if (root.activePlayerIndex !== 1 && sourceRect.width > 0) {
                        checkSeamlessSwitch(1);
                    }
                }
            }

            VideoOutput {
                id: videoOutput2
                source: qmlAvPlayer2
                smooth: !(root.gridEcoActive && (root.activePerfProfile === "eco" || root.activePerfProfile === "ultra_eco"))
                x: root.isOneToOne ? root.oneToOneX : -root.zoomX * width
                y: root.isOneToOne ? root.oneToOneY : -root.zoomY * height
                width: root.isOneToOne ? (sourceRect.width > 0 ? sourceRect.width : parent.width) : (parent.width / Math.max(0.001, root.zoomWidth))
                height: root.isOneToOne ? (sourceRect.height > 0 ? sourceRect.height : parent.height) : (parent.height / Math.max(0.001, root.zoomHeight))
                fillMode: root.videoOutputFillMode
                visible: (!root.isHikvision || hikPlayerSettings.useRealStreams) && !root.isDemoViewport
                opacity: activePlayerIndex === 2 ? 1.0 : 0.0
                z: activePlayerIndex === 2 ? 2 : 1

                onSourceRectChanged: {
                    if (root.isOneToOne && root.activePlayerIndex === 2) {
                        root.oneToOneX = Math.min(0, (videoContainer.width - sourceRect.width) / 2);
                        root.oneToOneY = Math.min(0, (videoContainer.height - sourceRect.height) / 2);
                    }
                    if (root.activePlayerIndex !== 2 && sourceRect.width > 0) {
                        checkSeamlessSwitch(2);
                    }
                }
            }

            // Demo mode static/sample camera feed renderer
            Image {
                id: demoImage
                readonly property bool demoPtzTransform: root.isDemoViewport && root.ptzAvailable && !root.isOneToOne && !root.isZoomed
                readonly property real demoEffectiveScale: 1.25 * root.demoPtzZoom
                visible: root.isDemoViewport && !root.isQuickPlayback && !root.pausedForArchive
                source: root.demoImageUrl
                cache: false
                asynchronous: true
                fillMode: root.videoFillMode === "fit" ? Image.PreserveAspectFit
                        : (root.videoFillMode === "stretch" ? Image.Stretch : Image.PreserveAspectCrop)
                x: demoPtzTransform
                    ? -((width - parent.width) / 2) * (1 + root.demoPtzPan)
                    : (root.isOneToOne ? root.oneToOneX : -root.zoomX * width)
                y: demoPtzTransform
                    ? -((height - parent.height) / 2) * (1 - root.demoPtzTilt)
                    : (root.isOneToOne ? root.oneToOneY : -root.zoomY * height)
                width: demoPtzTransform
                    ? (parent.width * demoEffectiveScale)
                    : (root.isOneToOne ? (sourceSize.width > 0 ? sourceSize.width : parent.width) : (parent.width / Math.max(0.001, root.zoomWidth)))
                height: demoPtzTransform
                    ? (parent.height * demoEffectiveScale)
                    : (root.isOneToOne ? (sourceSize.height > 0 ? sourceSize.height : parent.height) : (parent.height / Math.max(0.001, root.zoomHeight)))
                z: 2
            }

            // Hikvision C++ Painted Player renders mock layout only when real streams are disabled
            Loader {
                id: hikPlayerLoader
                active: root.isHikvision && !hikPlayerSettings.useRealStreams && root.visible && !root.isQuickPlayback && !root.pausedForArchive
                x: -root.zoomX * width
                y: -root.zoomY * height
                width: parent.width / Math.max(0.001, root.zoomWidth)
                height: parent.height / Math.max(0.001, root.zoomHeight)
                sourceComponent: HikvisionPlayer {
                    recorderIp: root.recorderIp
                    recorderPort: root.recorderPort
                    username: root.username
                    password: root.password
                    channelId: root.channelId
                    streamType: root.isSubStream ? 1 : 0
                }
            }

            Component {
                id: quickPlaybackPlayerComponent
                HikvisionArchivePlayer {
                    recorderIp: root.recorderIp
                    username: root.username
                    password: root.password
                    streamKey: root.recorderStreamKey
                    fillMode: root.videoFillMode
                    channelId: root.channelId
                    port: root.recorderPort
                    muted: root.muted
                    volume: root.volume
                    previewEnabled: root.quickPlaybackScrubPreview
                    previewWidth: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.generalSettings) ? rootWindow.generalSettings.playbackPreviewWidth : 640
                    previewMemoryMb: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.generalSettings) ? rootWindow.generalSettings.playbackPreviewMemoryMb : 64
                    property bool scrubbingGap: false
                    playerStatusMessage: scrubbingGap ? qsTr("LNG_00158") : ""
                    playerStatusIsError: scrubbingGap

                    onVideoSizeChanged: {
                        if (root.isOneToOne && root.isQuickPlayback) {
                            root.oneToOneX = Math.min(0, (videoContainer.width - videoWidth) / 2);
                            root.oneToOneY = Math.min(0, (videoContainer.height - videoHeight) / 2);
                        }
                    }
                }
            }

            Loader {
                id: quickPlaybackPlayerLoader
                z: 3
                active: root.isQuickPlayback
                visible: root.isQuickPlayback
                x: root.isOneToOne ? root.oneToOneX : -root.zoomX * width
                y: root.isOneToOne ? root.oneToOneY : -root.zoomY * height
                width: root.isOneToOne ? ((item && item.videoWidth > 0) ? item.videoWidth : videoContainer.width) : (videoContainer.width / Math.max(0.001, root.zoomWidth))
                height: root.isOneToOne ? ((item && item.videoHeight > 0) ? item.videoHeight : videoContainer.height) : (videoContainer.height / Math.max(0.001, root.zoomHeight))
                sourceComponent: quickPlaybackPlayerComponent

                onLoaded: {
                    root.tryAlignQuickPlaybackStart();
                }
            }

            // Live view for recorders with Stream Encryption: SDK RealPlay + PlayM4 decrypt/decode.
            Component {
                id: sdkLivePlayerComponent
                HikvisionArchivePlayer {
                    id: sdkLivePlayer
                    recorderIp: root.recorderIp
                    username: root.username
                    password: root.password
                    streamKey: root.recorderStreamKey
                    fillMode: root.videoFillMode
                    channelId: root.channelId
                    port: root.sdkPort || root.recorderPort || 8000
                    muted: root.muted
                    volume: root.volume
                    readonly property int requestedStreamType: root.isSubStream ? 1 : 0
                    property bool timedOutNoFrame: false
                    playerStatusMessage: sdkLoginFailed
                        ? qsTr("LNG_00725")
                        : (timedOutNoFrame ? qsTr("LNG_00798") : qsTr("LNG_00799"))
                    playerStatusIsError: sdkLoginFailed || timedOutNoFrame
                    Timer {
                        id: liveDecryptHintTimer
                        interval: 8000
                        repeat: false
                        onTriggered: {
                            if (!sdkLivePlayer.hasReceivedFrames()) {
                                sdkLivePlayer.timedOutNoFrame = true;
                            }
                        }
                    }
                    onVideoSizeChanged: {
                        if (videoWidth > 0) {
                            timedOutNoFrame = false;
                            liveDecryptHintTimer.stop();
                        }
                        if (root.isOneToOne && root.useSdkLive) {
                            root.oneToOneX = Math.min(0, (videoContainer.width - videoWidth) / 2);
                            root.oneToOneY = Math.min(0, (videoContainer.height - videoHeight) / 2);
                        }
                    }
                    function restartLive() {
                        if (recorderIp !== "") {
                            timedOutNoFrame = false;
                            liveDecryptHintTimer.restart();
                            playLive(requestedStreamType);
                        }
                    }
                    // Changing any connection property stops the stream (see the C++ setters),
                    // so restart it; Qt.callLater collapses several changes into one restart.
                    onRequestedStreamTypeChanged: Qt.callLater(restartLive)
                    onStreamKeyChanged: Qt.callLater(restartLive)
                    onRecorderIpChanged: Qt.callLater(restartLive)
                    onChannelIdChanged: Qt.callLater(restartLive)
                    onPortChanged: Qt.callLater(restartLive)
                    onUsernameChanged: Qt.callLater(restartLive)
                    onPasswordChanged: Qt.callLater(restartLive)
                    Component.onCompleted: Qt.callLater(restartLive)
                }
            }
            Loader {
                id: sdkLivePlayerLoader
                z: 3
                active: root.useSdkLive && root.visible && !root.isQuickPlayback && !root.pausedForArchive
                visible: active
                x: root.isOneToOne ? root.oneToOneX : -root.zoomX * width
                y: root.isOneToOne ? root.oneToOneY : -root.zoomY * height
                width: root.isOneToOne ? ((item && item.videoWidth > 0) ? item.videoWidth : videoContainer.width) : (videoContainer.width / Math.max(0.001, root.zoomWidth))
                height: root.isOneToOne ? ((item && item.videoHeight > 0) ? item.videoHeight : videoContainer.height) : (videoContainer.height / Math.max(0.001, root.zoomHeight))
                sourceComponent: sdkLivePlayerComponent
            }
        }

        Rectangle {
            id: freezeOverlay
            anchors.fill: parent
            color: "#99000000"
            visible: messageContainer.visible
            z: 2
        }

        Rectangle {
            id: messageContainer
            
            property int activeStatus: activePlayerIndex === 1 ? qmlAvPlayer1.status : qmlAvPlayer2.status
            property bool isPendingStagger: staggerStartTimer.running
            property bool isError: !isPendingStagger && (activeStatus === MediaPlayer.InvalidMedia || activeStatus === MediaPlayer.EndOfMedia || activeStatus === MediaPlayer.NoMedia)
            property string themeColor: isError ? "#e74c3c" : Theme.osdAccent
            property string themeIcon: isError ? "\u26A0" : "\u21BB"
            
            anchors.centerIn: parent
            width: messageRow.width + 30
            height: messageRow.height + 20
            color: "#cc000000"
            border.color: themeColor
            border.width: 1
            radius: 8
            visible: root.activeStreamUrl !== "" && !root.useSdkLive && !root.isDemoViewport && !root.isQuickPlayback && (!root.isHikvision || hikPlayerSettings.useRealStreams) && activeStatus !== MediaPlayer.Buffered
            z: 3

            Row {
                id: messageRow
                anchors.centerIn: parent
                spacing: 8
                Text {
                    text: messageContainer.themeIcon
                    color: messageContainer.themeColor
                    font.pixelSize: 18
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    id: message
                    color: messageContainer.themeColor
                    font.bold: true
                    font.pixelSize: 14
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Rectangle {
            id: restoringLiveOverlay
            anchors.fill: parent
            z: 10
            color: "black"
            visible: root.isRestoringLiveView && !root.isQuickPlayback && !root.pausedForArchive

            Rectangle {
                anchors.centerIn: parent
                width: restoringRow.width + 30
                height: restoringRow.height + 20
                color: "#cc000000"
                border.color: Theme.osdAccent
                border.width: 1
                radius: 8

                Row {
                    id: restoringRow
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        text: "\u21BB" // Refresh/Loading icon
                        color: Theme.osdAccent
                        font.pixelSize: 18
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: qsTr("LNG_00194")
                        color: Theme.osdAccent
                        font.bold: true
                        font.pixelSize: 14
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        Rectangle {
            id: archivePausedOverlay
            anchors.fill: parent
            z: 9
            color: "#e60a0f14"
            visible: root.pausedForArchive && !root.isQuickPlayback && root.source !== ""

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width - 16, archivePausedText.implicitWidth + 48)
                height: Math.max(32, archivePausedText.implicitHeight + 16)
                color: "#cc000000"
                border.color: Theme.osdBorder
                border.width: 1
                radius: 8

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8
                    Image {
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><rect x='6' y='4' width='4' height='16' rx='1'></rect><rect x='14' y='4' width='4' height='16' rx='1'></rect></svg>"
                        sourceSize.width: 16
                        sourceSize.height: 16
                        Layout.preferredWidth: 16
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                    }
                    Text {
                        id: archivePausedText
                        text: qsTr("LNG_00754")
                        color: Theme.osdTextMuted
                        font.bold: true
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
            }
        }

        QmlAVPlayer {
            id: qmlAvPlayer1

            autoLoad: false
            property bool isSubStreamOfPlayer: false
            maxPresentationFps: (root.gridEcoActive && root.activePerfProfile === "eco")
                ? root.activeEcoMaxFps
                : ((root.gridEcoActive && root.activePerfProfile === "ultra_eco" && root.layoutActiveCameraCount > 4) ? 2 : 0)
            maxPresentationWidth: (root.gridEcoActive && (root.activePerfProfile === "eco" || root.activePerfProfile === "ultra_eco")) ? 640 : 0
            keyFramesOnly: (root.gridEcoActive && root.activePerfProfile === "ultra_eco" && root.layoutActiveCameraCount > 4)
            fastDecode: (root.gridEcoActive && (root.activePerfProfile === "eco" || root.activePerfProfile === "ultra_eco"))
            skipNonRef: (root.gridEcoActive && root.activePerfProfile === "eco")
            pauseVideoPresentation: root.pausePresentationActive

            avOptions: {
                var avOpts = {};
                if (!root.ignoreGlobalAVFormatOptions) {
                    Object.assignDefault(avOpts, layoutsCollectionSettings.toJSValue("defaultAVFormatOptions"));
                }
                if (root.avOptions) {
                    for (var k in root.avOptions) {
                        avOpts[k] = root.avOptions[k];
                    }
                }
                if (root.isRemoteRecorder) {
                    avOpts["analyzeduration"] = 3000000;
                    avOpts["probesize"] = 2000000;
                    avOpts["stimeout"] = 15000000;
                    avOpts["timeout"] = 15000000;
                    avOpts["rw_timeout"] = 15000000;
                    avOpts["demuxer_timeout"] = 20000000;
                    avOpts["rtsp_transport"] = "tcp";
                    delete avOpts["fflags"];
                } else if (root.relaxedProbeActive) {
                    var curAnalyze = Number(avOpts["analyzeduration"]) || 0;
                    var curProbe = Number(avOpts["probesize"]) || 0;
                    avOpts["analyzeduration"] = Math.max(curAnalyze, 2000000);
                    avOpts["probesize"] = Math.max(curProbe, 1500000);
                    delete avOpts["fflags"];
                }
                if (typeof generalSettings !== "undefined" && generalSettings.disableAudio) {
                    avOpts["allowed_media_types"] = "video";
                }
                if (root.rtspTransport === "tcp" || root.rtspTransport === "udp") {
                    avOpts["rtsp_transport"] = root.rtspTransport;
                }
                if (avOpts["hwaccel"] === undefined || avOpts["hwaccel"] === "") {
                    avOpts["hwaccel"] = root.effectiveHwAccel;
                }
                return avOpts;
            }

            onStatusChanged: {
                handlePlayerStatus(1, status);
                updateMessageText();
            }

            onHasVideoChanged: {
                checkSeamlessSwitch(1);
            }

            onHasAudioChanged: {
                checkSeamlessSwitch(1);
            }

            onFramePresentedChanged: {
                if (framePresented) {
                    handleFramePresented(1);
                }
            }

            onBufferProgressChanged: {
                updateMessageText();
            }
        }

        QmlAVPlayer {
            id: qmlAvPlayer2

            autoLoad: false
            property bool isSubStreamOfPlayer: false
            maxPresentationFps: (root.gridEcoActive && root.activePerfProfile === "eco")
                ? root.activeEcoMaxFps
                : ((root.gridEcoActive && root.activePerfProfile === "ultra_eco" && root.layoutActiveCameraCount > 4) ? 2 : 0)
            maxPresentationWidth: (root.gridEcoActive && (root.activePerfProfile === "eco" || root.activePerfProfile === "ultra_eco")) ? 640 : 0
            keyFramesOnly: (root.gridEcoActive && root.activePerfProfile === "ultra_eco" && root.layoutActiveCameraCount > 4)
            fastDecode: (root.gridEcoActive && (root.activePerfProfile === "eco" || root.activePerfProfile === "ultra_eco"))
            skipNonRef: (root.gridEcoActive && root.activePerfProfile === "eco")
            pauseVideoPresentation: root.pausePresentationActive

            avOptions: {
                var avOpts2 = {};
                if (!root.ignoreGlobalAVFormatOptions) {
                    Object.assignDefault(avOpts2, layoutsCollectionSettings.toJSValue("defaultAVFormatOptions"));
                }
                if (root.avOptions) {
                    for (var k2 in root.avOptions) {
                        avOpts2[k2] = root.avOptions[k2];
                    }
                }
                if (root.isRemoteRecorder) {
                    avOpts2["analyzeduration"] = 3000000;
                    avOpts2["probesize"] = 2000000;
                    avOpts2["stimeout"] = 15000000;
                    avOpts2["timeout"] = 15000000;
                    avOpts2["rw_timeout"] = 15000000;
                    avOpts2["demuxer_timeout"] = 20000000;
                    avOpts2["rtsp_transport"] = "tcp";
                    delete avOpts2["fflags"];
                } else if (root.relaxedProbeActive) {
                    var curAnalyze2 = Number(avOpts2["analyzeduration"]) || 0;
                    var curProbe2 = Number(avOpts2["probesize"]) || 0;
                    avOpts2["analyzeduration"] = Math.max(curAnalyze2, 2000000);
                    avOpts2["probesize"] = Math.max(curProbe2, 1500000);
                    delete avOpts2["fflags"];
                }
                if (typeof generalSettings !== "undefined" && generalSettings.disableAudio) {
                    avOpts2["allowed_media_types"] = "video";
                }
                if (root.rtspTransport === "tcp" || root.rtspTransport === "udp") {
                    avOpts2["rtsp_transport"] = root.rtspTransport;
                }
                if (avOpts2["hwaccel"] === undefined || avOpts2["hwaccel"] === "") {
                    avOpts2["hwaccel"] = root.effectiveHwAccel;
                }
                return avOpts2;
            }

            onStatusChanged: {
                handlePlayerStatus(2, status);
                updateMessageText();
            }

            onHasVideoChanged: {
                checkSeamlessSwitch(2);
            }

            onHasAudioChanged: {
                checkSeamlessSwitch(2);
            }

            onFramePresentedChanged: {
                if (framePresented) {
                    handleFramePresented(2);
                }
            }

            onBufferProgressChanged: {
                updateMessageText();
            }
        }

        Timer {
            id: bitrateTimer
            interval: 1000
            running: (!root.isHikvision || hikPlayerSettings.useRealStreams) && !root.isDemoViewport && root.visible && (playbackState === MediaPlayer.PlayingState)
            repeat: true
            
            property var lastBytes: 0
            property string bitrateText: "0 kbps"

            onTriggered: {
                var activePlayer = activePlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
                var currentBytes = activePlayer.bytesRead();
                var diffBytes = currentBytes - lastBytes;
                if (diffBytes < 0) {
                    diffBytes = currentBytes; // handle player restart / reset
                }
                lastBytes = currentBytes;
                
                var bps = diffBytes * 8;
                if (bps >= 1000000) {
                    bitrateText = (bps / 1000000).toFixed(2) + " Mbps";
                } else if (bps >= 1000) {
                    bitrateText = Math.round(bps / 1000) + " kbps";
                } else {
                    bitrateText = bps + " bps";
                }
            }
            
            onRunningChanged: {
                if (!running) {
                    bitrateText = "0 kbps";
                    lastBytes = 0;
                }
            }
        }

        Rectangle {
            id: streamInfoBadge
            
            anchors {
                left: parent.left
                top: parent.top
                margins: 6
            }
            
            visible: (!viewSettings.showInfoOnHoverOnly || playerHoverArea.containsMouse) && viewSettings.showChannelStatus && (root.isQuickPlayback ? true : ((root.source !== "") && (root.isHikvision ? (root.recorderIp !== "") : (playbackState === MediaPlayer.PlayingState || status === MediaPlayer.Buffered || status === MediaPlayer.Buffering || status === MediaPlayer.Loading))))
            
            color: Theme.osdBadgeBg
            border {
                color: root.isQuickPlayback ? Theme.osdAccent : (root.activeIsSubStream ? Theme.primary : Theme.osdAccent)
                width: Theme.osdBorderWidth
            }
            radius: Theme.osdRadius
            
            implicitWidth: contentLayout.width + Theme.osdBadgePadX
            implicitHeight: contentLayout.height + 4
            
            Row {
                id: contentLayout
                anchors.centerIn: parent
                spacing: 4
                
                Text {
                    text: {
                        var quality = root.isQuickPlayback ? "MAIN" : (root.activeIsSubStream ? "SUB" : "MAIN");
                        var protocol = "RTSP";
                        if (root.useSdkLive || (root.isHikvision && typeof hikPlayerSettings !== "undefined" && !hikPlayerSettings.useRealStreams)) {
                            protocol = "HikSDK";
                        } else if (!root.isHikvision && root.source.toString().indexOf("http") === 0) {
                            protocol = "HTTP";
                        }
                        return quality + " | " + protocol;
                    }
                    color: (root.activeIsSubStream && !root.isQuickPlayback) ? Theme.osdBadgeSubText : Theme.osdBadgeMainText
                    font {
                        pixelSize: typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8
                        bold: true
                    }
                }
                
                Rectangle {
                    width: 1
                    height: Math.max(7, (typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8) - 1)
                    color: (root.activeIsSubStream && !root.isQuickPlayback) ? Theme.osdBadgeDividerSub : Theme.osdBadgeDividerMain
                    anchors.verticalCenter: parent.verticalCenter
                }
                
                Text {
                    visible: root.isQuickPlayback
                    text: root.quickPlaybackSpeed + "x"
                    color: Theme.osdBadgeSubText
                    font {
                        pixelSize: typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8
                        bold: true
                    }
                }

                Rectangle {
                    visible: root.isQuickPlayback
                    width: 1
                    height: Math.max(7, (typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8) - 1)
                    color: Theme.osdBadgeDividerSub
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: {
                        var fpsVal = 0;
                        if (root.isQuickPlayback && quickPlaybackPlayerLoader.item) {
                            fpsVal = quickPlaybackPlayerLoader.item.fps;
                        } else if (root.useSdkLive && sdkLivePlayerLoader.item) {
                            fpsVal = sdkLivePlayerLoader.item.fps;
                        } else if (root.isDemoViewport) {
                            fpsVal = 25;
                        } else if (root.isHikvision) {
                            if (hikPlayerSettings.useRealStreams) {
                                fpsVal = (root.activePlayerIndex === 1 ? qmlAvPlayer1.fps : qmlAvPlayer2.fps);
                            } else {
                                fpsVal = hikPlayer.fps;
                            }
                        } else {
                            fpsVal = (root.activePlayerIndex === 1 ? qmlAvPlayer1.fps : qmlAvPlayer2.fps);
                        }
                        return fpsVal + " FPS";
                    }
                    color: Theme.osdText
                    font {
                        pixelSize: typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8
                        bold: true
                    }
                }
                
                Rectangle {
                    width: 1
                    height: Math.max(7, (typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8) - 1)
                    color: (root.activeIsSubStream && !root.isQuickPlayback) ? Theme.osdBadgeDividerSub : Theme.osdBadgeDividerMain
                    anchors.verticalCenter: parent.verticalCenter
                    visible: (root.isQuickPlayback || root.useSdkLive) ? false : (!root.isHikvision || hikPlayerSettings.useRealStreams)
                }
                
                Text {
                    text: root.isDemoViewport ? (root.activeIsSubStream ? "420 kbps" : "1.85 Mbps") : bitrateTimer.bitrateText
                    color: Theme.osdText
                    font {
                        pixelSize: typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8
                    }
                    visible: (root.isQuickPlayback || root.useSdkLive) ? false : (!root.isHikvision || hikPlayerSettings.useRealStreams)
                }

                Rectangle {
                    width: 1
                    height: Math.max(7, (typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8) - 1)
                    color: root.activeHwDecoding ? "#5522c55e" : "#4494a3b8"
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !root.isQuickPlayback && !root.isDemoViewport
                }

                Text {
                    text: root.activeHwDecoding ? "GPU" : "CPU"
                    color: root.activeHwDecoding ? Theme.osdOk : Theme.osdTextMuted
                    font {
                        pixelSize: typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8
                        bold: true
                    }
                    visible: !root.isQuickPlayback && !root.isDemoViewport
                }
            }
        }

        // Optional detailed decoding badge in the top-left corner (driver, codec, estimated VRAM)
        Rectangle {
            id: decodingInfoBadge

            anchors {
                left: parent.left
                top: streamInfoBadge.visible ? streamInfoBadge.bottom : parent.top
                leftMargin: 6
                topMargin: streamInfoBadge.visible ? 4 : 6
            }

            visible: (!viewSettings.showInfoOnHoverOnly || playerHoverArea.containsMouse)
                     && viewSettings.showDecodingDetails
                     && (root.isQuickPlayback ? true : ((root.source !== "") && (root.isHikvision ? (root.recorderIp !== "") : (playbackState === MediaPlayer.PlayingState || status === MediaPlayer.Buffered || status === MediaPlayer.Buffering || status === MediaPlayer.Loading))))

            color: Theme.osdBadgeBg
            border {
                color: root.activeHwDecoding ? Theme.osdOk : "#64748b"
                width: Theme.osdBorderWidth
            }
            radius: Theme.osdRadius

            implicitWidth: decodingInfoText.implicitWidth + Theme.osdBadgePadX
            implicitHeight: decodingInfoText.implicitHeight + 4

            Text {
                id: decodingInfoText
                anchors.centerIn: parent
                text: {
                    var modeStr = root.activeHwDecoding ? "GPU" : "CPU";
                    var parts = [modeStr, root.activeDecoderName || "Software"];
                    if (root.activeVideoCodec !== "") {
                        parts.push(root.activeVideoCodec);
                    }
                    if (root.activeEstimatedVramMB > 0) {
                        var vramLabel = "~" + root.activeEstimatedVramMB.toFixed(1) + " MB VRAM";
                        if (!root.activeHwDecoding) {
                            vramLabel += " " + qsTr("LNG_00888");
                        }
                        parts.push(vramLabel);
                    }
                    return parts.join(" | ");
                }
                color: root.activeHwDecoding ? Theme.osdOk : Theme.osdText
                font {
                    pixelSize: typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8
                    bold: true
                }
            }
        }



        Rectangle {
            id: cameraInfoBadge
            
            anchors {
                left: parent.left
                bottom: parent.bottom
                leftMargin: 6
                bottomMargin: root.isQuickPlayback ? (quickPlaybackControlsPanel.height + 12) : 6
            }
            
            visible: (!viewSettings.showInfoOnHoverOnly || playerHoverArea.containsMouse) && viewSettings.showCameraInfo && root.isHikvision && root.cameraNameInfo !== ""
            
            color: Theme.osdBadgeBg
            border {
                color: Theme.primary
                width: Theme.osdBorderWidth
            }
            radius: Theme.osdRadius
            
            implicitWidth: cameraInfoText.implicitWidth + Theme.osdBadgePadX
            implicitHeight: cameraInfoText.implicitHeight + 4
            
            Text {
                id: cameraInfoText
                anchors.centerIn: parent
                text: root.cameraNameInfo
                color: Theme.osdText
                font {
                    pixelSize: typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8
                    bold: true
                }
            }
        }

        // MouseArea to handle mouse click-and-drag for ROI Zoom selection
        MouseArea {
            id: zoomMouseArea
            anchors.fill: parent
            enabled: root.isZoomSelectionMode
            hoverEnabled: true
            cursorShape: Qt.CrossCursor

            property real startX: 0
            property real startY: 0
            property real currentX: 0
            property real currentY: 0
            property bool isDragging: false

            onPressed: {
                startX = mouse.x;
                startY = mouse.y;
                currentX = mouse.x;
                currentY = mouse.y;
                isDragging = true;
            }

            onPositionChanged: {
                if (isDragging) {
                    var mx = Math.max(0, Math.min(mouse.x, parent.width));
                    var my = Math.max(0, Math.min(mouse.y, parent.height));

                    if (mouse.modifiers & Qt.ShiftModifier && parent.height > 0) {
                        var dx = mx - startX;
                        var dy = my - startY;
                        var w = Math.abs(dx);
                        var h = Math.abs(dy);
                        var ratio = parent.width / parent.height;

                        if (h > 0) {
                            if (w / ratio > h) {
                                h = w / ratio;
                            } else {
                                w = h * ratio;
                            }

                            var targetX = startX + (dx >= 0 ? w : -w);
                            var targetY = startY + (dy >= 0 ? h : -h);

                            if (targetX < 0 || targetX > parent.width || targetY < 0 || targetY > parent.height) {
                                var maxW = dx >= 0 ? parent.width - startX : startX;
                                var maxH = dy >= 0 ? parent.height - startY : startY;

                                var scaleX = w > 0 ? maxW / w : 1.0;
                                var scaleY = h > 0 ? maxH / h : 1.0;
                                var scale = Math.min(scaleX, scaleY);

                                w *= scale;
                                h *= scale;
                                targetX = startX + (dx >= 0 ? w : -w);
                                targetY = startY + (dy >= 0 ? h : -h);
                            }

                            mx = targetX;
                            my = targetY;
                        }
                    }
                    currentX = mx;
                    currentY = my;
                }
            }

            onReleased: {
                if (isDragging) {
                    isDragging = false;
                    var x1 = Math.min(startX, currentX);
                    var y1 = Math.min(startY, currentY);
                    var w = Math.abs(startX - currentX);
                    var h = Math.abs(startY - currentY);

                    // Ignore very small clicks/drags to avoid accidental zoom on clicks
                    if (w > 10 && h > 10) {
                        root.zoomX = x1 / parent.width;
                        root.zoomY = y1 / parent.height;
                        root.zoomWidth = w / parent.width;
                        root.zoomHeight = h / parent.height;
                        root.isZoomed = true;
                    }
                    root.isZoomSelectionMode = false;
                }
            }
        }

        // MouseArea to handle middle-click drag (wheel click and drag) for panning in 1:1 mode and zoom mode
        MouseArea {
            id: middleDragMouseArea
            anchors.fill: parent
            acceptedButtons: Qt.MiddleButton
            enabled: root.isOneToOne || root.isZoomed
            cursorShape: containsPress ? Qt.ClosedHandCursor : Qt.OpenHandCursor

            property real lastX: 0
            property real lastY: 0

            onPressed: {
                lastX = mouse.x;
                lastY = mouse.y;
            }

            onPositionChanged: {
                if (pressed) {
                    var dx = mouse.x - lastX;
                    var dy = mouse.y - lastY;

                    if (root.isOneToOne) {
                        var videoW;
                        var videoH;
                        if (root.isQuickPlayback) {
                            videoW = quickPlaybackPlayerLoader.width;
                            videoH = quickPlaybackPlayerLoader.height;
                        } else if (root.useSdkLive) {
                            videoW = sdkLivePlayerLoader.width;
                            videoH = sdkLivePlayerLoader.height;
                        } else if (root.isDemoViewport) {
                            videoW = demoImage.width;
                            videoH = demoImage.height;
                        } else {
                            var activeOutput = root.activePlayerIndex === 1 ? videoOutput1 : videoOutput2;
                            videoW = activeOutput.width;
                            videoH = activeOutput.height;
                        }

                        root.oneToOneX = Math.min(0, Math.max(parent.width - videoW, root.oneToOneX + dx));
                        root.oneToOneY = Math.min(0, Math.max(parent.height - videoH, root.oneToOneY + dy));
                    } else if (root.isZoomed && parent.width > 0 && parent.height > 0) {
                        var dZoomX = (dx / parent.width) * root.zoomWidth;
                        var dZoomY = (dy / parent.height) * root.zoomHeight;

                        root.zoomX = Math.max(0, Math.min(1.0 - root.zoomWidth, root.zoomX - dZoomX));
                        root.zoomY = Math.max(0, Math.min(1.0 - root.zoomHeight, root.zoomY - dZoomY));
                    }

                    lastX = mouse.x;
                    lastY = mouse.y;
                }
            }
        }

        // Selection rectangle outline
        Rectangle {
            id: selectionRect
            visible: zoomMouseArea.isDragging
            x: Math.min(zoomMouseArea.startX, zoomMouseArea.currentX)
            y: Math.min(zoomMouseArea.startY, zoomMouseArea.currentY)
            width: Math.abs(zoomMouseArea.startX - zoomMouseArea.currentX)
            height: Math.abs(zoomMouseArea.startY - zoomMouseArea.currentY)
            color: Theme.rgba(Theme.accent, 0.20) // translucent cyan
            border.color: Theme.osdAccent // solid cyan border
            border.width: 1
        }

        MouseArea {
            id: playerHoverArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton

            property bool isHovered: false

            function updateHoverState() {
                isHovered = containsMouse ||
                            snapshotMouseAreaBtn.containsMouse ||
                            (playbackBadge.visible && playbackMouseAreaBtn.containsMouse) ||
                            (quickPlaybackToggleBadge.visible && quickPlaybackToggleMouseArea.containsMouse) ||
                            oneToOneMouseAreaBtn.containsMouse ||
                            zoomMouseAreaBtn.containsMouse ||
                            (ptzBadge.visible && ptzMouseAreaBtn.containsMouse) ||
                            (volumeControl.visible && (muteMouseArea.containsMouse || sliderMouseArea.containsMouse || maxVolMouseArea.containsMouse || volumeSlider.pressed));
            }

            onContainsMouseChanged: updateHoverState()
            Component.onCompleted: updateHoverState()

            // Symmetrically placed unified action bar overlay on the bottom right
            Row {
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                    rightMargin: 6
                    bottomMargin: root.isQuickPlayback ? (quickPlaybackControlsPanel.height + 12) : 6
                }
                spacing: 6
                visible: (root.source !== "") && (!viewSettings.hoverControlIcons || playerHoverArea.isHovered)

                Rectangle {
                    id: volumeControl
                    height: 28
                    width: volumeRow.implicitWidth + 8
                    radius: 6
                    color: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.actionBarBgColor) ? rootWindow.actionBarBgColor() : Theme.osdBgStrong
                    border.color: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.actionBarBorderColor) ? rootWindow.actionBarBorderColor() : Theme.rgba(Theme.osdBorder, 0.60)
                    border.width: Theme.osdBorderWidth
                    visible: root.isFullScreen && root.hasAudio

                    Row {
                        id: volumeRow
                        anchors.centerIn: parent
                        spacing: 4
                        height: 26

                        Control {
                            id: muteButton
                            implicitWidth: 26
                            implicitHeight: 26
                            padding: 5
                            focusPolicy: Qt.NoFocus

                            background: Item {
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: 4
                                    color: muteMouseArea.pressed ? "#55ef4444" : (muteMouseArea.containsMouse ? "#38ef4444" : "transparent")
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                }
                            }

                            contentItem: Image {
                                sourceSize: Qt.size(32, 32)
                                fillMode: Image.PreserveAspectFit
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconDanger) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='11 5 6 9 2 9 2 15 6 15 11 19 11 5'></polygon><line x1='23' y1='9' x2='17' y2='15'></line><line x1='17' y1='9' x2='23' y2='15'></line></svg>"
                            }

                            MouseArea {
                                id: muteMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                                onClicked: {
                                    if (root.layoutModel && root.index !== -1) {
                                        var vItem = root.layoutModel.get(root.index);
                                        if (vItem) vItem.volume = 0.0;
                                    } else {
                                        root.volume = 0.0;
                                    }
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: muteMouseArea.containsMouse
                            ToolTip.text: qsTr("LNG_00106")
                        }

                        Slider {
                            id: volumeSlider
                            width: 106
                            height: 26
                            padding: 0
                            from: 0.0
                            to: 1.0
                            value: root.volume
                            focusPolicy: Qt.NoFocus
                            onMoved: {
                                if (root.layoutModel && root.index !== -1) {
                                    var vItem = root.layoutModel.get(root.index);
                                    if (vItem) vItem.volume = value;
                                } else {
                                    root.volume = value;
                                }
                            }

                            background: Rectangle {
                                x: volumeSlider.leftPadding
                                y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                                implicitWidth: 106
                                implicitHeight: 4
                                width: volumeSlider.availableWidth
                                height: implicitHeight
                                radius: 2
                                color: Theme.bgSurface

                                Rectangle {
                                    width: volumeSlider.visualPosition * parent.width
                                    height: parent.height
                                    color: Theme.osdAccent
                                    radius: 2
                                    layer.enabled: true
                                    layer.effect: Glow {
                                        radius: 4
                                        samples: 8
                                        color: Theme.osdAccent
                                        transparentBorder: true
                                    }
                                }
                            }

                            handle: Rectangle {
                                x: volumeSlider.leftPadding + volumeSlider.visualPosition * (volumeSlider.availableWidth - width)
                                y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                                implicitWidth: 12
                                implicitHeight: 12
                                radius: 6
                                color: volumeSlider.pressed ? Theme.sliderHandlePressed : (sliderMouseArea.containsMouse ? Theme.sliderHandleHover : Theme.primary)
                                border.color: Theme.osdText
                                border.width: volumeSlider.pressed ? 2 : 1
                            }

                            MouseArea {
                                id: sliderMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.NoButton
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                            }

                            Connections {
                                target: volumeSlider
                                function onPressedChanged() { playerHoverArea.updateHoverState() }
                            }
                        }

                        Control {
                            id: maxVolButton
                            implicitWidth: 26
                            implicitHeight: 26
                            padding: 5
                            focusPolicy: Qt.NoFocus

                            background: Item {
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: 4
                                    color: maxVolMouseArea.pressed ? Theme.rgba(Theme.accent, 0.33) : (maxVolMouseArea.containsMouse ? "#3800f5d4" : "transparent")
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                }
                            }

                            contentItem: Image {
                                sourceSize: Qt.size(32, 32)
                                fillMode: Image.PreserveAspectFit
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='11 5 6 9 2 9 2 15 6 15 11 19 11 5'></polygon><path d='M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07'></path></svg>"
                            }

                            MouseArea {
                                id: maxVolMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                                onClicked: {
                                    if (root.layoutModel && root.index !== -1) {
                                        var vItem = root.layoutModel.get(root.index);
                                        if (vItem) vItem.volume = 1.0;
                                    } else {
                                        root.volume = 1.0;
                                    }
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: maxVolMouseArea.containsMouse
                            ToolTip.text: qsTr("LNG_00157")
                        }
                    }
                }

                Rectangle {
                    id: actionBarContainer
                    height: 28
                    width: actionBarRow.implicitWidth + 2
                    radius: 6
                    color: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.actionBarBgColor) ? rootWindow.actionBarBgColor() : Theme.osdBgStrong
                    border.color: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.actionBarBorderColor) ? rootWindow.actionBarBorderColor() : Theme.rgba(Theme.osdBorder, 0.60)
                    border.width: Theme.osdBorderWidth
                    visible: root.source !== ""

                    Row {
                        id: actionBarRow
                        anchors.centerIn: parent
                        spacing: 0
                        height: 26

                        Control {
                            id: snapshotBadge
                            focusPolicy: Qt.NoFocus

                            property bool isSavingSnapshot: false

                            Timer {
                                id: snapshotBadgeTimer
                                interval: 1000
                                onTriggered: snapshotBadge.isSavingSnapshot = false
                            }

                            implicitWidth: 30
                            implicitHeight: 26
                            padding: 5
                            visible: root.source !== ""

                            background: Item {
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: 4
                                    color: (snapshotBadge.isSavingSnapshot || snapshotMouseAreaBtn.pressed) ? "#55ff7a00" :
                                        (snapshotMouseAreaBtn.containsMouse ? "#38ff7a00" : "transparent")
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                }
                                Rectangle {
                                    visible: snapshotBadge.isSavingSnapshot
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: 5
                                    anchors.rightMargin: 5
                                    anchors.bottomMargin: 1
                                    height: 2
                                    radius: 1
                                    color: Theme.primary
                                }
                            }

                            contentItem: Image {
                                sourceSize: Qt.size(32, 32)
                                fillMode: Image.PreserveAspectFit
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" +
                                    ((snapshotBadge.isSavingSnapshot || snapshotMouseAreaBtn.pressed) ? Theme.svg(Theme.iconPrimary) :
                                     (snapshotMouseAreaBtn.containsMouse ? Theme.svg(Theme.iconWarn) : Theme.svg(Theme.osdActionIcon))) +
                                    "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z'></path><circle cx='12' cy='13' r='4'></circle></svg>"
                            }

                            MouseArea {
                                id: snapshotMouseAreaBtn
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                                onClicked: {
                                    root.takeSnapshot(false);
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: snapshotMouseAreaBtn.containsMouse
                            ToolTip.text: qsTr("LNG_00156")
                        }

                        Rectangle {
                            width: 1
                            height: 16
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.rgba(Theme.textMuted, 0.25)
                            visible: playbackBadge.visible
                        }

                        Control {
                            id: playbackBadge
                            focusPolicy: Qt.NoFocus

                            implicitWidth: 30
                            implicitHeight: 26
                            padding: 5
                            visible: root.source !== "" && root.isHikvision
                            onVisibleChanged: playerHoverArea.updateHoverState()

                            background: Item {
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: 4
                                    color: playbackMouseAreaBtn.pressed ? "#5538bdf8" : (playbackMouseAreaBtn.containsMouse ? "#3838bdf8" : "transparent")
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                }
                            }

                            contentItem: Image {
                                sourceSize: Qt.size(32, 32)
                                fillMode: Image.PreserveAspectFit
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" +
                                    (playbackMouseAreaBtn.pressed ? Theme.svg(Theme.infoHover) : (playbackMouseAreaBtn.containsMouse ? Theme.svg(Theme.iconInfo) : Theme.svg(Theme.osdActionIcon))) +
                                    "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='5 3 19 12 5 21 5 3'></polygon></svg>"
                            }

                            MouseArea {
                                id: playbackMouseAreaBtn
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                                onClicked: {
                                    var recInfo = {
                                        "ip": root.recorderIp,
                                        "port": root.sdkPort || root.recorderPort || 8000,
                                        "sdkPort": root.sdkPort || root.recorderPort || 8000,
                                        "httpPort": root.httpPort || 80,
                                        "rtspPort": root.rtspPort || 554,
                                        "username": root.username,
                                        "password": root.password
                                    };
                                    var camName = root.cameraNameInfo || ("Camera " + root.channelId);

                                    rootWindow.openPlaybackWindow(recInfo, root.channelId, camName);
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: playbackMouseAreaBtn.containsMouse
                            ToolTip.text: qsTr("LNG_00193")
                        }

                        Rectangle {
                            width: 1
                            height: 16
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.rgba(Theme.textMuted, 0.25)
                            visible: quickPlaybackToggleBadge.visible
                        }

                        Control {
                            id: quickPlaybackToggleBadge
                            focusPolicy: Qt.NoFocus

                            implicitWidth: 30
                            implicitHeight: 26
                            padding: 5
                            visible: root.source !== "" && root.isHikvision
                            onVisibleChanged: playerHoverArea.updateHoverState()

                            background: Item {
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: 4
                                    color: root.isQuickPlayback ?
                                        ((quickPlaybackToggleMouseArea.pressed || quickPlaybackToggleMouseArea.containsMouse) ? "#5522c55e" : "#4022c55e") :
                                        (quickPlaybackToggleMouseArea.pressed ? "#5522c55e" : (quickPlaybackToggleMouseArea.containsMouse ? "#3822c55e" : "transparent"))
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                }
                                Rectangle {
                                    visible: root.isQuickPlayback
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: 5
                                    anchors.rightMargin: 5
                                    anchors.bottomMargin: 1
                                    height: 2
                                    radius: 1
                                    color: Theme.osdOk
                                }
                            }

                            contentItem: Image {
                                sourceSize: Qt.size(32, 32)
                                fillMode: Image.PreserveAspectFit
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" +
                                    ((root.isQuickPlayback || quickPlaybackToggleMouseArea.containsMouse || quickPlaybackToggleMouseArea.pressed) ? Theme.svg(Theme.iconOptionsUpdate) : Theme.svg(Theme.osdActionIcon)) +
                                    "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M3 2v6h6'></path><path d='M3 13a9 9 0 1 0 3-7.7L3 8'></path></svg>"
                            }

                            MouseArea {
                                id: quickPlaybackToggleMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                                onClicked: {
                                    root.isQuickPlayback = !root.isQuickPlayback;
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: quickPlaybackToggleMouseArea.containsMouse
                            ToolTip.text: root.isQuickPlayback ? qsTr("LNG_00192") : qsTr("LNG_00191")
                        }

                        Rectangle {
                            width: 1
                            height: 16
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.rgba(Theme.textMuted, 0.25)
                            visible: oneToOneBadge.visible
                        }

                        Control {
                            id: oneToOneBadge
                            focusPolicy: Qt.NoFocus

                            implicitWidth: 30
                            implicitHeight: 26
                            padding: 5
                            visible: root.source !== ""

                            background: Item {
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: 4
                                    color: root.isOneToOne ?
                                        ((oneToOneMouseAreaBtn.pressed || oneToOneMouseAreaBtn.containsMouse) ? "#55a855f7" : "#40a855f7") :
                                        (oneToOneMouseAreaBtn.pressed ? "#55a855f7" : (oneToOneMouseAreaBtn.containsMouse ? "#38a855f7" : "transparent"))
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                }
                                Rectangle {
                                    visible: root.isOneToOne
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: 5
                                    anchors.rightMargin: 5
                                    anchors.bottomMargin: 1
                                    height: 2
                                    radius: 1
                                    color: Theme.purple
                                }
                            }

                            contentItem: Image {
                                sourceSize: Qt.size(32, 32)
                                fillMode: Image.PreserveAspectFit
                                source: (root.isOneToOne || oneToOneMouseAreaBtn.containsMouse || oneToOneMouseAreaBtn.pressed) ?
                                    "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconNewWindowHover) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M6 8.5L8 7v10M16 8.5L18 7v10'></path><circle cx='12' cy='10' r='1' fill='" + Theme.svg(Theme.iconNewWindowHover) + "' stroke='none'></circle><circle cx='12' cy='14' r='1' fill='" + Theme.svg(Theme.iconNewWindowHover) + "' stroke='none'></circle></svg>" :
                                    "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.osdActionIcon) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M6 8.5L8 7v10M16 8.5L18 7v10'></path><circle cx='12' cy='10' r='1' fill='" + Theme.svg(Theme.osdActionIcon) + "' stroke='none'></circle><circle cx='12' cy='14' r='1' fill='" + Theme.svg(Theme.osdActionIcon) + "' stroke='none'></circle></svg>"
                            }

                            MouseArea {
                                id: oneToOneMouseAreaBtn
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                                onClicked: {
                                    root.isOneToOne = !root.isOneToOne;
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: oneToOneMouseAreaBtn.containsMouse
                            ToolTip.text: root.isOneToOne ? qsTr("LNG_00155") : qsTr("LNG_00154")
                        }

                        Rectangle {
                            width: 1
                            height: 16
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.rgba(Theme.textMuted, 0.25)
                            visible: ptzBadge.visible
                        }

                        Control {
                            id: ptzBadge
                            focusPolicy: Qt.NoFocus

                            implicitWidth: 30
                            implicitHeight: 26
                            padding: 4
                            visible: root.ptzAvailable

                            background: Item {
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: 4
                                    color: root.ptzMode ?
                                        ((ptzMouseAreaBtn.pressed || ptzMouseAreaBtn.containsMouse) ? Theme.rgba(Theme.accent, 0.33) : "#4000f5d4") :
                                        (ptzMouseAreaBtn.pressed ? Theme.rgba(Theme.accent, 0.33) : (ptzMouseAreaBtn.containsMouse ? "#3800f5d4" : "transparent"))
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                }
                                Rectangle {
                                    visible: root.ptzMode
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: 5
                                    anchors.rightMargin: 5
                                    anchors.bottomMargin: 1
                                    height: 2
                                    radius: 1
                                    color: Theme.osdAccent
                                }
                            }

                            // Four-way arrows icon
                            contentItem: Image {
                                sourceSize: Qt.size(32, 32)
                                fillMode: Image.PreserveAspectFit
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" +
                                        ((root.ptzMode || ptzMouseAreaBtn.containsMouse || ptzMouseAreaBtn.pressed) ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.osdActionIcon)) +
                                        "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polyline points='5 9 2 12 5 15'></polyline><polyline points='9 5 12 2 15 5'></polyline><polyline points='15 19 12 22 9 19'></polyline><polyline points='19 9 22 12 19 15'></polyline><line x1='2' y1='12' x2='22' y2='12'></line><line x1='12' y1='2' x2='12' y2='22'></line></svg>"
                            }

                            MouseArea {
                                id: ptzMouseAreaBtn
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                                onClicked: {
                                    root.requestViewportFocus();
                                    root.ptzStop();
                                    root.ptzMode = !root.ptzMode;
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: ptzMouseAreaBtn.containsMouse
                            ToolTip.text: qsTr("LNG_00771")
                        }

                        Rectangle {
                            width: 1
                            height: 16
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.rgba(Theme.textMuted, 0.25)
                            visible: zoomBadge.visible
                        }

                        Control {
                            id: zoomBadge
                            focusPolicy: Qt.NoFocus

                            implicitWidth: 30
                            implicitHeight: 26
                            padding: 5
                            visible: root.source !== ""

                            background: Item {
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    radius: 4
                                    color: root.isZoomed ?
                                        (zoomMouseAreaBtn.pressed ? "#70ef4444" : (zoomMouseAreaBtn.containsMouse ? "#55ef4444" : "#38ef4444")) :
                                        (root.isZoomSelectionMode ?
                                            ((zoomMouseAreaBtn.pressed || zoomMouseAreaBtn.containsMouse) ? Theme.rgba(Theme.accent, 0.33) : "#4000f5d4") :
                                            (zoomMouseAreaBtn.pressed ? Theme.rgba(Theme.accent, 0.33) : (zoomMouseAreaBtn.containsMouse ? "#3800f5d4" : "transparent"))
                                        )
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                }
                                Rectangle {
                                    visible: root.isZoomed || root.isZoomSelectionMode
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: 5
                                    anchors.rightMargin: 5
                                    anchors.bottomMargin: 1
                                    height: 2
                                    radius: 1
                                    color: root.isZoomed ? Theme.osdDanger : Theme.osdAccent
                                }
                            }

                            contentItem: Image {
                                sourceSize: Qt.size(32, 32)
                                fillMode: Image.PreserveAspectFit
                                source: root.isZoomed ?
                                    "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconDanger) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='11' cy='11' r='8'></circle><line x1='21' y1='21' x2='16.65' y2='16.65'></line><line x1='8' y1='11' x2='14' y2='11'></line></svg>" :
                                    ((root.isZoomSelectionMode || zoomMouseAreaBtn.containsMouse || zoomMouseAreaBtn.pressed) ?
                                        "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='11' cy='11' r='8'></circle><line x1='21' y1='21' x2='16.65' y2='16.65'></line><line x1='11' y1='8' x2='11' y2='14'></line><line x1='8' y1='11' x2='14' y2='11'></line></svg>" :
                                        "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.osdActionIcon) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='11' cy='11' r='8'></circle><line x1='21' y1='21' x2='16.65' y2='16.65'></line><line x1='11' y1='8' x2='11' y2='14'></line><line x1='8' y1='11' x2='14' y2='11'></line></svg>"
                                    )
                            }

                            MouseArea {
                                id: zoomMouseAreaBtn
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onContainsMouseChanged: playerHoverArea.updateHoverState()
                                onClicked: {
                                    if (root.isZoomed) {
                                        // Reset zoom
                                        root.zoomX = 0;
                                        root.zoomY = 0;
                                        root.zoomWidth = 1;
                                        root.zoomHeight = 1;
                                        root.isZoomed = false;
                                        root.isZoomSelectionMode = false;
                                    } else {
                                        // Toggle selection mode
                                        root.isZoomSelectionMode = !root.isZoomSelectionMode;
                                    }
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: zoomMouseAreaBtn.containsMouse
                            ToolTip.text: root.isZoomed ? qsTr("LNG_00153") : (root.isZoomSelectionMode ? qsTr("LNG_00190") : qsTr("LNG_00189"))
                        }
                    }
                }
            }
        }

        // --- PTZ D-PAD OVERLAY (press and hold to move, release to stop; drag corner handle to reposition) ---
        Item {
            id: ptzPad
            visible: root.ptzAvailable && root.ptzMode
            property bool hasCustomPos: false
            property real customXRatio: 0.0
            property real customYRatio: 0.5
            readonly property real padMargin: 8
            width: Math.max(132, root.isDemoViewport ? demoPtzReadoutBadge.width : 132)
            height: 166 + (root.isDemoViewport ? (demoPtzReadoutBadge.height + 6) : 0)
            transformOrigin: Item.TopLeft
            scale: Math.max(0.55, Math.min(1.0, Math.min((parent.height - 28) / height, (parent.width - 24) / (width + 12))))
            readonly property real scaledW: width * scale
            readonly property real scaledH: height * scale
            readonly property real maxX: Math.max(padMargin, parent.width - scaledW - padMargin)
            readonly property real maxY: Math.max(padMargin, parent.height - scaledH - padMargin)
            x: hasCustomPos
                ? (padMargin + customXRatio * Math.max(0, maxX - padMargin))
                : Math.min(10, maxX)
            y: hasCustomPos
                ? (padMargin + customYRatio * Math.max(0, maxY - padMargin))
                : Math.max(padMargin, (parent.height - scaledH) / 2)
            z: 50

            readonly property string arrowSvg: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconHover) + "' stroke-width='2.6' stroke-linecap='round' stroke-linejoin='round'><polyline points='6 15 12 9 18 15'></polyline></svg>"

            // Corner grip handle to drag the PTZ pad anywhere inside the viewport (double-click resets position)
            Rectangle {
                id: ptzDragHandle
                x: ptzWheel.x
                y: ptzWheel.y
                z: 5
                width: 20
                height: 20
                radius: 10
                color: dragHandleArea.pressed ? Theme.rgba(Theme.accent, 0.33) : (dragHandleArea.containsMouse ? Theme.bgHover : Theme.osdBgStrong)
                border.color: dragHandleArea.pressed || dragHandleArea.containsMouse ? "#cc00f5d4" : "#802a3540"
                border.width: 1

                Image {
                    anchors.centerIn: parent
                    width: 12
                    height: 12
                    sourceSize: Qt.size(24, 24)
                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" +
                            ((dragHandleArea.pressed || dragHandleArea.containsMouse) ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconHover)) +
                            "'><circle cx='9' cy='6' r='1.7'></circle><circle cx='15' cy='6' r='1.7'></circle><circle cx='9' cy='12' r='1.7'></circle><circle cx='15' cy='12' r='1.7'></circle><circle cx='9' cy='18' r='1.7'></circle><circle cx='15' cy='18' r='1.7'></circle></svg>"
                }

                MouseArea {
                    id: dragHandleArea
                    anchors.fill: parent
                    hoverEnabled: true
                    preventStealing: true
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                    property real startMouseX: 0
                    property real startMouseY: 0
                    property real startPadX: 0
                    property real startPadY: 0

                    onPressed: {
                        root.requestViewportFocus();
                        root.ptzStop();
                        var pt = mapToItem(ptzPad.parent, mouse.x, mouse.y);
                        startMouseX = pt.x;
                        startMouseY = pt.y;
                        startPadX = ptzPad.x;
                        startPadY = ptzPad.y;
                    }

                    onPositionChanged: {
                        if (!pressed) return;
                        var pt = mapToItem(ptzPad.parent, mouse.x, mouse.y);
                        var nx = Math.max(ptzPad.padMargin, Math.min(ptzPad.maxX, startPadX + (pt.x - startMouseX)));
                        var ny = Math.max(ptzPad.padMargin, Math.min(ptzPad.maxY, startPadY + (pt.y - startMouseY)));
                        ptzPad.customXRatio = (ptzPad.maxX > ptzPad.padMargin) ? (nx - ptzPad.padMargin) / (ptzPad.maxX - ptzPad.padMargin) : 0;
                        ptzPad.customYRatio = (ptzPad.maxY > ptzPad.padMargin) ? (ny - ptzPad.padMargin) / (ptzPad.maxY - ptzPad.padMargin) : 0;
                        ptzPad.hasCustomPos = true;
                    }

                    onDoubleClicked: {
                        ptzPad.hasCustomPos = false;
                    }
                }
            }

            // Corner close button (mirrors the drag handle on the right side) - stops movement and hides the PTZ pad
            Rectangle {
                id: ptzCloseButton
                x: ptzWheel.x + ptzWheel.width - width
                y: ptzWheel.y
                z: 5
                width: 20
                height: 20
                radius: 10
                color: closePadArea.pressed ? "#55ff3333" : (closePadArea.containsMouse ? Theme.bgHover : Theme.osdBgStrong)
                border.color: closePadArea.pressed || closePadArea.containsMouse ? "#ccff3333" : "#802a3540"
                border.width: 1

                Image {
                    anchors.centerIn: parent
                    width: 10
                    height: 10
                    sourceSize: Qt.size(24, 24)
                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" +
                            ((closePadArea.pressed || closePadArea.containsMouse) ? Theme.svg(Theme.iconDanger) : Theme.svg(Theme.iconHover)) +
                            "' stroke-width='3' stroke-linecap='round'><line x1='5' y1='5' x2='19' y2='19'></line><line x1='19' y1='5' x2='5' y2='19'></line></svg>"
                }

                MouseArea {
                    id: closePadArea
                    anchors.fill: parent
                    hoverEnabled: true
                    preventStealing: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.ptzStop();
                        root.ptzMode = false;
                        root.requestViewportFocus();
                    }
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: closePadArea.containsMouse
                ToolTip.text: qsTr("LNG_00100")
            }

            Item {
                id: ptzWheel
                width: 132
                height: 132
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "#88121214"
                    border.color: "#802a3540"
                    border.width: 1
                }

                Repeater {
                    // command, x, y, rotation
                    model: [
                        { cmd: 21, x: 44, y: 4,  rot: 0   },  // TILT_UP
                        { cmd: 24, x: 84, y: 44, rot: 90  },  // PAN_RIGHT
                        { cmd: 22, x: 44, y: 84, rot: 180 },  // TILT_DOWN
                        { cmd: 23, x: 4,  y: 44, rot: 270 },  // PAN_LEFT
                        { cmd: 25, x: 14, y: 14, rot: 315 },  // UP_LEFT
                        { cmd: 26, x: 74, y: 14, rot: 45  },  // UP_RIGHT
                        { cmd: 28, x: 74, y: 74, rot: 135 },  // DOWN_RIGHT
                        { cmd: 27, x: 14, y: 74, rot: 225 }   // DOWN_LEFT
                    ]
                    delegate: Rectangle {
                        readonly property bool diagonal: modelData.rot % 90 !== 0
                        x: modelData.x
                        y: modelData.y
                        width: 44
                        height: 44
                        radius: width / 2
                        color: padArea.pressed ? Theme.rgba(Theme.accent, 0.33) : (padArea.containsMouse ? Theme.bgHover : "transparent")
                        border.color: padArea.pressed || padArea.containsMouse ? "#cc00f5d4" : "transparent"
                        border.width: 1
                        opacity: diagonal ? 0.75 : 1.0

                        Image {
                            anchors.centerIn: parent
                            width: diagonal ? 16 : 22
                            height: width
                            sourceSize: Qt.size(32, 32)
                            source: ptzPad.arrowSvg
                            rotation: modelData.rot
                        }

                        MouseArea {
                            id: padArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            onPressed: {
                                root.requestViewportFocus();
                                root.ptzStart(modelData.cmd);
                            }
                            onReleased: root.ptzStop()
                            onCanceled: root.ptzStop()
                        }
                    }
                }

                // Center: speed selector (click = faster, right click = slower)
                Rectangle {
                    anchors.centerIn: parent
                    width: 36
                    height: 36
                    radius: 18
                    color: speedArea.containsMouse ? Theme.bgHover : Theme.osdBgStrong
                    border.color: "#cc8898a6"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: root.ptzSpeed
                        color: Theme.osdAccent
                        font.bold: true
                        font.pixelSize: 14
                    }

                    MouseArea {
                        id: speedArea
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.requestViewportFocus();
                            if (mouse.button === Qt.RightButton) {
                                root.ptzSpeed = Math.max(1, root.ptzSpeed - 1);
                            } else {
                                root.ptzSpeed = root.ptzSpeed >= 7 ? 1 : root.ptzSpeed + 1;
                            }
                        }
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: speedArea.containsMouse
                    ToolTip.text: qsTr("LNG_00772")
                }
            }

            // Optical zoom buttons under the pad
            Row {
                id: ptzZoomRow
                anchors.top: ptzWheel.bottom
                anchors.topMargin: 6
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10

                Repeater {
                    model: [ { cmd: 11, label: "+" }, { cmd: 12, label: "−" } ]
                    delegate: Rectangle {
                        width: 34
                        height: 28
                        radius: 14
                        color: zoomPadArea.pressed ? Theme.rgba(Theme.accent, 0.33) : (zoomPadArea.containsMouse ? Theme.bgHover : Theme.osdBgStrong)
                        border.color: zoomPadArea.pressed || zoomPadArea.containsMouse ? "#cc00f5d4" : "#802a3540"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: Theme.osdText
                            font.bold: true
                            font.pixelSize: 16
                        }

                        MouseArea {
                            id: zoomPadArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            preventStealing: true
                            onPressed: {
                                root.requestViewportFocus();
                                root.ptzStart(modelData.cmd);
                            }
                            onReleased: root.ptzStop()
                            onCanceled: root.ptzStop()
                        }
                    }
                }
            }

            // Demo Mode virtual PTZ telemetry readout
            Rectangle {
                id: demoPtzReadoutBadge
                visible: root.isDemoViewport
                anchors.top: ptzZoomRow.bottom
                anchors.topMargin: 4
                anchors.horizontalCenter: parent.horizontalCenter
                width: demoPtzReadout.implicitWidth + 10
                height: demoPtzReadout.implicitHeight + 4
                radius: 4
                color: "#aa121214"
                border.color: Theme.rgba(Theme.accent, 0.50)
                border.width: Theme.osdBorderWidth

                Text {
                    id: demoPtzReadout
                    anchors.centerIn: parent
                    text: "P:" + Math.round(root.demoPtzPan * 90) + "° T:" + Math.round(root.demoPtzTilt * 45) + "° " + root.demoPtzZoom.toFixed(1) + "x"
                    color: Theme.osdAccent
                    font.pixelSize: typeof viewSettings !== "undefined" ? viewSettings.viewportBadgeFontSize : 8
                    font.bold: true
                }
            }
        }

        // --- QUICK PLAYBACK CONTROLS PANEL (floating & vertically draggable) ---
        Rectangle {
            id: quickPlaybackControlsPanel
            readonly property real edgeMargin: 2
            readonly property real maxTravel: Math.max(0, (parent ? parent.height : 0) - height - edgeMargin * 2)
            x: edgeMargin
            width: Math.max(0, (parent ? parent.width : 0) - edgeMargin * 2)
            height: root.qpShowMotionLane ? 51 : 48
            y: Math.max(edgeMargin, Math.min((parent ? parent.height : 0) - height - edgeMargin,
                                             edgeMargin + maxTravel * (1 - root.qpBarBottomRatio)))
            radius: 7
            color: Theme.rgba(Theme.osdActionBarBgBase, root.isFullScreen ? 0.88 : 0.82)
            border.color: (qpHandleDragArea.pressed || qpPanelDragArea.pressed) ? Theme.osdAccent : Theme.osdBorder
            border.width: 1
            visible: root.isQuickPlayback

            MouseArea {
                id: qpPanelDragArea
                anchors.fill: parent
                hoverEnabled: true
                preventStealing: true
                property real grabOffsetY: 0
                onPressed: {
                    mouse.accepted = true;
                    var p = mapToItem(quickPlaybackControlsPanel.parent, mouse.x, mouse.y);
                    grabOffsetY = p.y - quickPlaybackControlsPanel.y;
                }
                onPositionChanged: {
                    if (!pressed || quickPlaybackControlsPanel.maxTravel <= 0) return;
                    var p = mapToItem(quickPlaybackControlsPanel.parent, mouse.x, mouse.y);
                    var desiredY = p.y - grabOffsetY;
                    var ratio = 1 - ((desiredY - quickPlaybackControlsPanel.edgeMargin) / quickPlaybackControlsPanel.maxTravel);
                    root.qpBarBottomRatio = Math.max(0, Math.min(1, ratio));
                }
                onReleased: mouse.accepted = true
                onDoubleClicked: {
                    mouse.accepted = true;
                    root.qpBarBottomRatio = 0;
                }
            }

            Slider {
                id: qpSlider
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    leftMargin: 1
                    rightMargin: 1
                    topMargin: 1
                }
                height: root.qpShowMotionLane ? 21 : 18
                from: 0
                to: 1800
                stepSize: 1
                focusPolicy: Qt.NoFocus
                padding: 0
                leftPadding: 0
                rightPadding: 0
                topPadding: 0
                bottomPadding: 0
                leftInset: 0
                rightInset: 0
                topInset: 0
                bottomInset: 0

                Component.onCompleted: value = root.quickPlaybackOffset
                Connections {
                    target: root
                    function onQuickPlaybackOffsetChanged() {
                        if (!qpSlider.pressed) {
                            qpSlider.value = root.quickPlaybackOffset;
                        }
                    }
                    function onIsQuickPlaybackChanged() {
                        qpSlider.value = root.quickPlaybackOffset;
                    }
                }
                
                onPressedChanged: {
                    if (pressed) {
                        // User took manual control — do not let a late search response snap the playhead back
                        root.pendingQuickPlaybackSeek = false;
                        if (root.quickPlaybackScrubPreview) {
                            var pressedSec = Math.round(value);
                            root.quickPlaybackOffset = pressedSec;
                            root.scrubQuickPlaybackToOffset(pressedSec);
                        } else if (quickPlaybackPlayerLoader.item) {
                            quickPlaybackPlayerLoader.item.pause();
                        }
                    } else {
                        root.pendingQuickPlaybackSeek = false;
                        var releasedSec = Math.round(value);
                        root.quickPlaybackOffset = releasedSec;
                        if (root.quickPlaybackActivationTime && quickPlaybackPlayerLoader.item) {
                            var uiSeekMs = root.quickPlaybackActivationTime.getTime() - (1800 - releasedSec) * 1000;
                            root.startQuickPlaybackAtUiTime(uiSeekMs);
                        }
                    }
                }
                onMoved: {
                    if (pressed) {
                        var movedSec = Math.round(value);
                        root.quickPlaybackOffset = movedSec;
                        root.scrubQuickPlaybackToOffset(movedSec);
                    }
                }

                background: Rectangle {
                    anchors.fill: parent
                    radius: 6
                    color: Theme.rgba(Theme.osdBgStrong, 0.85)

                    // Square off the lower half where the timeline meets the controls row
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 6
                        color: Theme.rgba(Theme.osdBgStrong, 0.85)
                    }

                    Canvas {
                        id: qpTimelineCanvas
                        anchors.fill: parent
                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.clearRect(0, 0, width, height);

                            var clockOffsetMs = root.getQuickPlaybackClockOffsetMs();
                            var showMotionLane = root.qpShowMotionLane;
                            var motionLaneH = showMotionLane ? 2 : 0;
                            var recTopY = showMotionLane ? 3 : 0;
                            var recH = Math.max(1, height - recTopY);

                            // 0. Dedicated motion detection lane above the recording bar (matches Archive: 2 px, Theme.timelineMotionBar)
                            if (showMotionLane) {
                                ctx.fillStyle = Theme.rgba(Theme.osdBgStrong, 0.94);
                                ctx.fillRect(0, 0, width, motionLaneH);
                                ctx.fillStyle = Theme.rgba(Theme.osdText, 0.14);
                                ctx.fillRect(0, motionLaneH, width, 1);

                                if (root.quickPlaybackActivationTime && root.quickPlaybackMotionSegments.length > 0) {
                                    var mWindowStartMs = root.quickPlaybackActivationTime.getTime() - 1800000;
                                    var mWindowEndMs = root.quickPlaybackActivationTime.getTime();
                                    ctx.fillStyle = Theme.svgHex(Theme.timelineMotionBar);
                                    for (var mk = 0; mk < root.quickPlaybackMotionSegments.length; mk++) {
                                        var mSeg = root.quickPlaybackMotionSegments[mk];
                                        if (!mSeg) continue;
                                        var mSegStartMs = Math.max(mWindowStartMs, mSeg.startTime + clockOffsetMs);
                                        var mSegEndMs = Math.min(mWindowEndMs, mSeg.endTime + clockOffsetMs);
                                        if (mSegStartMs < mSegEndMs) {
                                            var mx1 = ((mSegStartMs - mWindowStartMs) / 1800000) * width;
                                            var mw = Math.max(1.5, ((mSegEndMs - mSegStartMs) / 1800000) * width);
                                            ctx.fillRect(mx1, 0, Math.min(width - mx1, mw), motionLaneH);
                                        }
                                    }
                                }
                            }

                            // 1. Availability segments
                            ctx.fillStyle = Theme.rgba(Theme.osdAccent, root.isFullScreen ? 0.55 : 0.45);
                            for (var k = 0; k < root.quickPlaybackSegments.length; k++) {
                                var seg = root.quickPlaybackSegments[k];
                                if (!seg) continue;
                                var windowStartMs = root.quickPlaybackActivationTime ? (root.quickPlaybackActivationTime.getTime() - 1800000) : 0;
                                var windowEndMs = root.quickPlaybackActivationTime ? root.quickPlaybackActivationTime.getTime() : 0;
                                var segStartMs = Math.max(windowStartMs, seg.startTime + clockOffsetMs);
                                var segEndMs = Math.min(windowEndMs, seg.endTime + clockOffsetMs);
                                if (segStartMs < segEndMs && root.quickPlaybackActivationTime) {
                                    var x1 = ((segStartMs - windowStartMs) / 1800000) * width;
                                    var w = ((segEndMs - segStartMs) / 1800000) * width;
                                    ctx.fillRect(x1, recTopY, w, recH);
                                }
                            }

                            // 2. Timeline ticks & minute scale
                            var windowStartMs = root.quickPlaybackActivationTime ? (root.quickPlaybackActivationTime.getTime() - 1800000) : 0;
                            var windowEndMs = root.quickPlaybackActivationTime ? root.quickPlaybackActivationTime.getTime() : 0;
                            var startMinMs = Math.ceil(windowStartMs / 60000) * 60000;
                            var endMinMs = Math.floor(windowEndMs / 60000) * 60000;

                            for (var mMs = startMinMs; mMs <= endMinMs; mMs += 60000) {
                                var tx = ((mMs - windowStartMs) / 1800000) * width;
                                var d = new Date(mMs);
                                var isFiveMin = (d.getMinutes() % 5 === 0);
                                
                                ctx.fillStyle = isFiveMin ? Theme.svgHex(Theme.osdText) : "rgba(255, 255, 255, 0.5)";
                                var tickHeight = isFiveMin ? 6 : 3;
                                ctx.fillRect(tx, height - tickHeight, 1, tickHeight);
                                
                                if (isFiveMin) {
                                    var displayH = d.getHours();
                                    var displayM = d.getMinutes();
                                    var timeStr = (displayH < 10 ? "0" : "") + displayH + ":" + (displayM < 10 ? "0" : "") + displayM;
                                    
                                    ctx.font = "bold 9px sans-serif";
                                    
                                    // Black shadow/outline for extreme contrast on video background
                                    ctx.fillStyle = "#000000";
                                    ctx.fillText(timeStr, tx - 12 + 1, height - 8 + 1);
                                    
                                    // White foreground text
                                    ctx.fillStyle = Theme.svgHex(Theme.osdText);
                                    ctx.fillText(timeStr, tx - 12, height - 8);
                                }
                            }
                        }

                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()

                        Connections {
                            target: Theme
                            function onCurrentThemeIdChanged() { qpTimelineCanvas.requestPaint(); }
                        }

                        Connections {
                            target: root
                            function onQuickPlaybackSegmentsChanged() { qpTimelineCanvas.requestPaint(); }
                            function onQuickPlaybackMotionSegmentsChanged() { qpTimelineCanvas.requestPaint(); }
                            function onQuickPlaybackMotionStatusChanged() { qpTimelineCanvas.requestPaint(); }
                            function onQpShowMotionBarChanged() { qpTimelineCanvas.requestPaint(); }
                            function onQuickPlaybackActivationTimeChanged() { qpTimelineCanvas.requestPaint(); }
                        }

                        Connections {
                            target: (typeof rootWindow !== "undefined") ? rootWindow : null
                            function onRecorderClockOffsetCacheChanged() {
                                if (root.isQuickPlayback) {
                                    qpTimelineCanvas.requestPaint();
                                }
                            }
                        }
                    }
                    
                    Rectangle {
                        width: qpSlider.visualPosition * parent.width
                        height: parent.height
                        color: Theme.osdAccent
                        opacity: 0.1
                    }
                }
                
                handle: Rectangle {
                    x: qpSlider.leftPadding + qpSlider.visualPosition * qpSlider.availableWidth - width / 2
                    y: qpSlider.topPadding
                    implicitWidth: 2
                    implicitHeight: qpSlider.height
                    color: Theme.osdDanger
                }
            }

            RowLayout {
                id: qpButtonsRow
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                    leftMargin: 8
                    rightMargin: 8
                    bottomMargin: 3
                }
                height: 24
                spacing: 6

                CctvButton {
                    id: qpPlayPauseBtn
                    focusPolicy: Qt.NoFocus
                    isMini: true
                    isTransparent: true
                    iconSource: {
                        var colorStr = Theme.svg(qpPlayPauseBtn.hovered ? Theme.osdAccent : Theme.osdText);
                        if (root.isQuickPlaybackPaused) {
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='none'><polygon points='8 5 19 12 8 19 8 5'></polygon></svg>";
                        } else {
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='none'><rect x='6' y='4' width='4' height='16' rx='1'></rect><rect x='14' y='4' width='4' height='16' rx='1'></rect></svg>";
                        }
                    }
                    background: Rectangle {
                        color: qpPlayPauseBtn.pressed ? Theme.rgba(Theme.osdText, 0.22) : (qpPlayPauseBtn.hovered ? Theme.rgba(Theme.osdText, 0.14) : "transparent")
                        radius: height / 2
                        border.color: qpPlayPauseBtn.hovered ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.22)
                        border.width: 1
                    }
                    onClicked: {
                        root.isQuickPlaybackPaused = !root.isQuickPlaybackPaused;
                        if (root.isQuickPlaybackPaused) {
                            if (quickPlaybackPlayerLoader.item) {
                                quickPlaybackPlayerLoader.item.pause();
                            }
                        } else {
                            if (quickPlaybackPlayerLoader.item) {
                                quickPlaybackPlayerLoader.item.resume();
                            }
                        }
                    }
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered
                    ToolTip.text: root.isQuickPlaybackPaused ? qsTr("LNG_00128") : qsTr("LNG_00129")
                }

                TextField {
                    id: qpTimeInput
                    Layout.preferredWidth: 66
                    Layout.minimumWidth: 58
                    Layout.preferredHeight: 20
                    visible: parent.width > 220
                    selectByMouse: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 4
                    rightPadding: 4
                    topPadding: 0
                    bottomPadding: 0
                    font.pixelSize: 10
                    font.bold: true
                    color: root.qpTimeInputHasError ? Theme.osdDanger : Theme.osdText
                    placeholderText: "HH:mm:ss"
                    text: "--:--:--"
                    function syncFromPlayhead() {
                        if (!activeFocus) {
                            text = root.quickPlaybackActivationTime
                                ? root.formatTime(new Date(root.quickPlaybackActivationTime.getTime() - (1800 - root.quickPlaybackOffset) * 1000))
                                : "--:--:--";
                        }
                    }
                    Component.onCompleted: syncFromPlayhead()
                    Connections {
                        target: root
                        function onQuickPlaybackOffsetChanged() { qpTimeInput.syncFromPlayhead(); }
                        function onQuickPlaybackActivationTimeChanged() { qpTimeInput.syncFromPlayhead(); }
                    }
                    background: Rectangle {
                        color: qpTimeInput.activeFocus ? Theme.rgba(Theme.osdBgStrong, 0.96) : Theme.rgba(Theme.osdBgStrong, 0.65)
                        radius: 4
                        border.color: root.qpTimeInputHasError ? Theme.osdDanger : (qpTimeInput.activeFocus ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.28))
                        border.width: 1
                    }
                    onActiveFocusChanged: {
                        if (!activeFocus) {
                            root.qpTimeInputHasError = false;
                            root.qpTimeInputErrorText = "";
                            qpTimeInput.syncFromPlayhead();
                        }
                    }
                    onTextEdited: {
                        if (root.qpTimeInputHasError) {
                            root.qpTimeInputHasError = false;
                            root.qpTimeInputErrorText = "";
                        }
                    }
                    onAccepted: {
                        if (root.seekQuickPlaybackToTimeText(text)) {
                            focus = false;
                            root.requestViewportFocus();
                            qpTimeInput.syncFromPlayhead();
                        }
                    }
                    Keys.onEscapePressed: {
                        root.qpTimeInputHasError = false;
                        root.qpTimeInputErrorText = "";
                        focus = false;
                        root.requestViewportFocus();
                        qpTimeInput.syncFromPlayhead();
                    }
                    ToolTip.delay: root.qpTimeInputHasError ? 0 : Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered || (activeFocus && root.qpTimeInputHasError)
                    ToolTip.text: {
                        if (root.qpTimeInputHasError && root.qpTimeInputErrorText !== "") {
                            return root.qpTimeInputErrorText;
                        }
                        if (!root.quickPlaybackActivationTime) return qsTr("LNG_01202");
                        var wEnd = root.quickPlaybackActivationTime;
                        var wStart = new Date(wEnd.getTime() - 1800000);
                        return qsTr("LNG_01204").arg(root.formatTime(wStart)).arg(root.formatTime(wEnd));
                    }
                }

                Text {
                    id: qpTimeDisplay
                    color: Theme.osdTextMuted
                    font.pixelSize: 10
                    font.bold: true
                    visible: parent.width > 300
                    text: root.quickPlaybackActivationTime ? ("(" + root.formatRelativeTime(root.quickPlaybackOffset) + ")") : ""
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    id: qpDragHandle
                    Layout.preferredWidth: 44
                    Layout.minimumWidth: 30
                    Layout.preferredHeight: 18
                    radius: 9
                    color: qpHandleDragArea.pressed
                        ? Theme.rgba(Theme.osdAccent, 0.25)
                        : (qpHandleDragArea.containsMouse ? Theme.rgba(Theme.osdText, 0.16) : Theme.rgba(Theme.osdText, 0.08))
                    border.color: (qpHandleDragArea.pressed || qpHandleDragArea.containsMouse)
                        ? Theme.osdAccent
                        : Theme.rgba(Theme.osdText, 0.20)
                    border.width: 1

                    Image {
                        anchors.centerIn: parent
                        width: 18
                        height: 12
                        sourceSize: Qt.size(36, 24)
                        fillMode: Image.PreserveAspectFit
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 12' fill='" +
                                Theme.svg((qpHandleDragArea.pressed || qpHandleDragArea.containsMouse) ? Theme.osdAccent : Theme.osdText) +
                                "'><circle cx='5' cy='3.5' r='1.5'></circle><circle cx='12' cy='3.5' r='1.5'></circle><circle cx='19' cy='3.5' r='1.5'></circle><circle cx='5' cy='8.5' r='1.5'></circle><circle cx='12' cy='8.5' r='1.5'></circle><circle cx='19' cy='8.5' r='1.5'></circle></svg>"
                    }

                    MouseArea {
                        id: qpHandleDragArea
                        anchors.fill: parent
                        hoverEnabled: true
                        preventStealing: true
                        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        property real grabOffsetY: 0
                        onPressed: {
                            mouse.accepted = true;
                            var p = mapToItem(quickPlaybackControlsPanel.parent, mouse.x, mouse.y);
                            grabOffsetY = p.y - quickPlaybackControlsPanel.y;
                        }
                        onPositionChanged: {
                            if (!pressed || quickPlaybackControlsPanel.maxTravel <= 0) return;
                            var p = mapToItem(quickPlaybackControlsPanel.parent, mouse.x, mouse.y);
                            var desiredY = p.y - grabOffsetY;
                            var ratio = 1 - ((desiredY - quickPlaybackControlsPanel.edgeMargin) / quickPlaybackControlsPanel.maxTravel);
                            root.qpBarBottomRatio = Math.max(0, Math.min(1, ratio));
                        }
                        onReleased: mouse.accepted = true
                        onDoubleClicked: {
                            mouse.accepted = true;
                            root.qpBarBottomRatio = 0;
                        }
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: qpHandleDragArea.containsMouse && !qpHandleDragArea.pressed
                    ToolTip.text: qsTr("LNG_01209")
                }

                Item { Layout.fillWidth: true }

                CctvButton {
                    id: qpMotionBtn
                    focusPolicy: Qt.NoFocus
                    isMini: true
                    isTransparent: true
                    visible: root.isHikvision && root.recorderIp !== ""
                    opacity: root.qpMotionUnavailable ? 0.65 : (root.quickPlaybackMotionStatus === "loading" ? 0.75 : 1.0)
                    readonly property bool showSlash: root.qpMotionUnavailable || root.qpMotionFailed || !root.qpShowMotionBar
                    iconSource: {
                        var isActive = !root.qpMotionUnavailable && !root.qpMotionFailed && root.qpShowMotionBar;
                        var colorStr = root.qpMotionUnavailable
                            ? Theme.svg(Theme.osdTextMuted)
                            : (qpMotionBtn.hovered
                                ? Theme.svg(Theme.osdAccent)
                                : (isActive ? Theme.svg(Theme.timelineMotionBar) : Theme.svg(Theme.osdTextMuted)));
                        var slashSvg = qpMotionBtn.showSlash
                            ? "<line x1='3' y1='3' x2='21' y2='21' stroke='" + colorStr + "' stroke-width='2.2'></line>"
                            : "";
                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='5' r='2'></circle><path d='m9 20 2-6 3 2 2 4'></path><path d='M7 11l4-2 3 2 3-2'></path><path d='M3 7c1-1.5 2.5-1.5 3.5 0'></path><path d='M17.5 7c1-1.5 2.5-1.5 3.5 0'></path>" + slashSvg + "</svg>";
                    }
                    background: Rectangle {
                        readonly property bool isActive: !root.qpMotionUnavailable && !root.qpMotionFailed && root.qpShowMotionBar
                        color: root.qpMotionUnavailable
                            ? "transparent"
                            : (qpMotionBtn.pressed
                                ? Theme.rgba(Theme.timelineMotionBar, 0.24)
                                : (qpMotionBtn.hovered
                                    ? Theme.rgba(Theme.osdText, 0.14)
                                    : (isActive ? Theme.rgba(Theme.timelineMotionBar, 0.14) : "transparent")))
                        radius: height / 2
                        border.color: root.qpMotionUnavailable
                            ? Theme.rgba(Theme.osdText, 0.16)
                            : (qpMotionBtn.hovered
                                ? Theme.osdAccent
                                : (isActive ? Theme.rgba(Theme.timelineMotionBar, 0.55) : Theme.rgba(Theme.osdText, 0.22)))
                        border.width: 1
                    }
                    onClicked: {
                        if (root.qpMotionUnavailable) {
                            return;
                        }
                        if (root.qpMotionFailed) {
                            root.qpShowMotionBar = true;
                            root.requestQuickPlaybackMotionSearch();
                            return;
                        }
                        root.qpShowMotionBar = !root.qpShowMotionBar;
                        if (root.qpShowMotionBar && root.quickPlaybackMotionStatus === "idle" &&
                            root.quickPlaybackSegments.length > 0) {
                            root.requestQuickPlaybackMotionSearch();
                        }
                    }
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered
                    ToolTip.text: {
                        if (root.quickPlaybackMotionStatus === "disabled") return qsTr("LNG_01219");
                        if (root.quickPlaybackMotionStatus === "unsupported") return qsTr("LNG_01220");
                        if (root.quickPlaybackMotionStatus === "failed") return qsTr("LNG_01221");
                        if (root.quickPlaybackMotionStatus === "loading") return qsTr("LNG_01222");
                        return root.qpShowMotionBar ? qsTr("LNG_00736") : qsTr("LNG_00737");
                    }
                }

                CctvButton {
                    id: qpOpenArchiveBtn
                    focusPolicy: Qt.NoFocus
                    isMini: true
                    isTransparent: true
                    visible: root.isHikvision && root.recorderIp !== ""
                    iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(qpOpenArchiveBtn.hovered ? Theme.osdAccent : Theme.osdText) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='18' height='18' rx='2'></rect><polygon points='10 8 16 12 10 16 10 8'></polygon></svg>"
                    background: Rectangle {
                        color: qpOpenArchiveBtn.pressed ? Theme.rgba(Theme.osdText, 0.22) : (qpOpenArchiveBtn.hovered ? Theme.rgba(Theme.osdText, 0.14) : "transparent")
                        radius: height / 2
                        border.color: qpOpenArchiveBtn.hovered ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.22)
                        border.width: 1
                    }
                    onClicked: {
                        var recInfo = root.buildCurrentRecorderInfo();
                        var camName = root.cameraNameInfo || ("Camera " + root.channelId);
                        var targetMs = root.getQuickPlaybackPlayheadUiMs();
                        rootWindow.openPlaybackWindow(recInfo, root.channelId, camName, targetMs);
                    }
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered
                    ToolTip.text: qsTr("LNG_01200")
                }

                CctvButton {
                    id: qpDownloadBtn
                    focusPolicy: Qt.NoFocus
                    isMini: true
                    isTransparent: true
                    visible: root.isHikvision && root.recorderIp !== ""
                    iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(qpDownloadBtn.hovered ? Theme.osdAccent : Theme.osdText) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4'></path><polyline points='7 10 12 15 17 10'></polyline><line x1='12' y1='15' x2='12' y2='3'></line></svg>"
                    background: Rectangle {
                        color: qpDownloadBtn.pressed ? Theme.rgba(Theme.osdText, 0.22) : (qpDownloadBtn.hovered ? Theme.rgba(Theme.osdText, 0.14) : "transparent")
                        radius: height / 2
                        border.color: qpDownloadBtn.hovered ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.22)
                        border.width: 1
                    }
                    onClicked: {
                        var recInfo = root.buildCurrentRecorderInfo();
                        var camName = root.cameraNameInfo || ("Camera " + root.channelId);
                        var playheadMs = root.getQuickPlaybackPlayheadUiMs();
                        var nowMs = root.quickPlaybackActivationTime ? root.quickPlaybackActivationTime.getTime() : Date.now();
                        if (playheadMs <= 0) playheadMs = nowMs - 15 * 60000;
                        var endMs = Math.min(nowMs, playheadMs + 15 * 60000);
                        var startMs = (endMs - playheadMs < 60000) ? Math.max(nowMs - 1800000, endMs - 15 * 60000) : playheadMs;
                        rootWindow.openDownloadDialogForCamera(recInfo, root.channelId, camName, new Date(startMs), new Date(endMs));
                    }
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered
                    ToolTip.text: qsTr("LNG_01201")
                }

                CctvButton {
                    id: qpSpeedBtn
                    focusPolicy: Qt.NoFocus
                    text: root.quickPlaybackSpeed + "x"
                    isMini: true
                    isTransparent: true
                    contentItem: Text {
                        text: qpSpeedBtn.text
                        color: qpSpeedBtn.hovered ? Theme.osdAccent : Theme.osdText
                        font.bold: true
                        font.pixelSize: Theme.fontSizeXs
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: qpSpeedBtn.pressed ? Theme.rgba(Theme.osdText, 0.22) : (qpSpeedBtn.hovered ? Theme.rgba(Theme.osdText, 0.14) : "transparent")
                        radius: height / 2
                        border.color: qpSpeedBtn.hovered ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.22)
                        border.width: 1
                    }
                    onClicked: {
                        if (root.quickPlaybackSpeed === 1) root.quickPlaybackSpeed = 2;
                        else if (root.quickPlaybackSpeed === 2) root.quickPlaybackSpeed = 4;
                        else root.quickPlaybackSpeed = 1;
                        if (quickPlaybackPlayerLoader.item) {
                            quickPlaybackPlayerLoader.item.setPlaybackSpeed(root.quickPlaybackSpeed);
                        }
                    }
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered
                    ToolTip.text: qsTr("LNG_00188")
                }

                CctvButton {
                    id: qpCloseBtn
                    focusPolicy: Qt.NoFocus
                    isMini: true
                    isTransparent: false
                    iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconOnDanger) + "' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'><line x1='18' y1='6' x2='6' y2='18'></line><line x1='6' y1='6' x2='18' y2='18'></line></svg>"
                    background: Rectangle {
                        color: qpCloseBtn.pressed
                            ? "rgba(185, 28, 28, 0.95)"
                            : (qpCloseBtn.hovered ? "rgba(239, 68, 68, 0.95)" : "rgba(220, 38, 38, 0.78)")
                        radius: height / 2
                        border.color: qpCloseBtn.hovered ? "#ff9494" : "#ff5c5c"
                        border.width: 1
                    }
                    onClicked: {
                        root.isQuickPlayback = false;
                    }
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered
                    ToolTip.text: qsTr("LNG_00187")
                }
            }
        }

        Timer {
            id: quickPlaybackTimer
            interval: 1000
            repeat: true
            onTriggered: {
                if (root.isQuickPlayback && !root.isQuickPlaybackPaused && !qpSlider.pressed) {
                    var nextOffset = root.quickPlaybackOffset + root.quickPlaybackSpeed;
                    if (nextOffset > 1800) {
                        nextOffset = 1800;
                        root.isQuickPlaybackPaused = true;
                        if (quickPlaybackPlayerLoader.item) {
                            quickPlaybackPlayerLoader.item.pause();
                        }
                    }
                    root.quickPlaybackOffset = nextOffset;
                }
            }
        }
    }

    function play() {
        if (activePlayerIndex === 1) qmlAvPlayer1.play();
        else qmlAvPlayer2.play();
    }

    function reload() {
        if (activeStreamUrl !== "" && !root.isQuickPlayback && !root.pausedForArchive) {
            console.log("[Player] Manual reload triggered for: " + activeCameraId);
            seamlessSwitchTimer.stop();
            seamlessSwitchTimeoutTimer.stop();
            autoReconnectTimer.stop();
            root.consecutiveSubStreamFailures = 0;
            root.subStreamEverPresented = false;
            root.reconnectAttempts = 0;
            var inactivePlayer = activePlayerIndex === 1 ? qmlAvPlayer2 : qmlAvPlayer1;
            inactivePlayer.source = "";
            inactivePlayer.isSubStreamOfPlayer = false;
            var activePlayer = activePlayerIndex === 1 ? qmlAvPlayer1 : qmlAvPlayer2;
            activePlayer.hwAccelPriority = root.isFullScreen;
            activePlayer.source = "";
            activePlayer.isSubStreamOfPlayer = root.isSubStream;
            activePlayer.source = activeStreamUrl;
            activePlayer.play();
        }
    }
//    function pause() { mediaPlayer.pause(); }
//    function seek(position) { mediaPlayer.seek(position); }
    function stop() {
        hwSwitchTimer.stop();
        staggerStartTimer.stop();
        staggerStartTimer.pendingUrl = "";
        autoReconnectTimer.stop();
        seamlessSwitchTimer.stop();
        seamlessSwitchTimeoutTimer.stop();
        qmlAvPlayer1.source = "";
        qmlAvPlayer1.isSubStreamOfPlayer = false;
        qmlAvPlayer2.source = "";
        qmlAvPlayer2.isSubStreamOfPlayer = false;
        activeStreamUrl = "";
        activeCameraId = "";
    }

    function parseUri(uri) {
        var s = String(uri).trim();
        if (s.indexOf("hikvision://") !== -1) {
            parseHikvisionUri(uri);
        } else if (s.indexOf("rtsp://") !== -1) {
            parseRtspUri(uri);
        }
    }

    function parseRtspUri(uri) {
        var s = String(uri).trim();
        var idx = s.indexOf("rtsp://");
        if (idx === -1) return;

        var content = s.substring(idx + 7); // after "rtsp://"

        // Split at "/" for path
        var slashIdx = content.indexOf("/");
        var mainPart = (slashIdx !== -1) ? content.substring(0, slashIdx) : content;
        var pathPart = (slashIdx !== -1) ? content.substring(slashIdx + 1) : "";

        if (pathPart.length > 0) {
            // Find channel ID from path, e.g. "Streaming/Channels/401"
            var channelMatch = pathPart.match(/(\d+)/);
            if (channelMatch) {
                var chanNum = parseInt(channelMatch[1]);
                if (chanNum >= 100) {
                    channelId = Math.floor(chanNum / 100);
                } else {
                    channelId = chanNum;
                }
            } else {
                channelId = 1;
            }
        }

        // Split at "@" for credentials and address (find LAST '@' in mainPart)
        var atIdx = mainPart.lastIndexOf("@");
        var addrPort = "";
        if (atIdx !== -1) {
            var credsPart = mainPart.substring(0, atIdx);
            addrPort = mainPart.substring(atIdx + 1);
            var colonIdx = credsPart.indexOf(":");
            if (colonIdx !== -1) {
                username = decodeURIComponent(credsPart.substring(0, colonIdx));
                password = decodeURIComponent(credsPart.substring(colonIdx + 1));
            } else {
                username = decodeURIComponent(credsPart);
                password = "";
            }
        } else {
            addrPort = mainPart;
            username = "";
            password = "";
        }

        // Split at ":" for ip and port
        var ipPort = addrPort.split(":");
        recorderIp = (ipPort[0] || "").trim();
        var explicitPort = (ipPort.length > 1) ? parseInt(ipPort[1]) : 0;

        // Resolve SDK, HTTP, RTSP ports by searching in configured recorders
        sdkPort = 8000;
        recorderPort = 8000;
        httpPort = 80;
        rtspPort = explicitPort > 0 ? explicitPort : 554;
        rtspTransport = "";
        isRemoteRecorder = false;
        recorderDisablePtz = false;
        cameraDisablePtz = false;
        try {
            var jsonStr = rootWindow.hikvisionRecordersJson;
            if (jsonStr) {
                var recordersList = JSON.parse(jsonStr);
                for (var i = 0; i < recordersList.length; ++i) {
                    var rec = recordersList[i];
                    var recIp = (rec.ip || "").trim();
                    var cleanRecIp = recIp.split(":")[0];
                    if (recIp === recorderIp || cleanRecIp === recorderIp) {
                        sdkPort = parseInt(rec.sdkPort || rec.port) || 8000;
                        recorderPort = sdkPort;
                        httpPort = parseInt(rec.httpPort || (rec.port == 8000 ? 80 : rec.port)) || 80;
                        rtspPort = parseInt(rec.rtspPort) || explicitPort || 554;
                        rtspTransport = rec.rtspTransport || "";
                        isRemoteRecorder = !!rec.remoteRecorder;
                        recorderDisablePtz = !!rec.disablePtz;
                        if (rec.cameras) {
                            for (var ci = 0; ci < rec.cameras.length; ++ci) {
                                if (rec.cameras[ci] && parseInt(rec.cameras[ci].channelId) === channelId) {
                                    cameraDisablePtz = !!rec.cameras[ci].disablePtz;
                                    break;
                                }
                            }
                        }
                        if (!username && rec.username) username = rec.username;
                        if (!password && rec.password) password = rec.password;
                        break;
                    }
                }
            }
        } catch (e) {
            console.log("[Player QML Error] Failed to resolve recorder ports from JSON:", e);
        }
    }

    function parseHikvisionUri(uri) {
        var s = String(uri).trim();
        var idx = s.indexOf("hikvision://");
        if (idx === -1) return;
        
        var content = s.substring(idx + 12); // after "hikvision://"
        
        // Split at "/" for channel
        var slashIdx = content.indexOf("/");
        var mainPart = (slashIdx !== -1) ? content.substring(0, slashIdx) : content;
        var pathPart = (slashIdx !== -1) ? content.substring(slashIdx + 1) : "";

        if (pathPart.length > 0) {
            channelId = parseInt(pathPart) || 1;
        }
        
        // Split at "@" for credentials and address
        var atIdx = mainPart.lastIndexOf("@");
        var addrPort = "";
        if (atIdx !== -1) {
            var credsPart = mainPart.substring(0, atIdx);
            addrPort = mainPart.substring(atIdx + 1);
            var colonIdx = credsPart.indexOf(":");
            if (colonIdx !== -1) {
                username = decodeURIComponent(credsPart.substring(0, colonIdx));
                password = decodeURIComponent(credsPart.substring(colonIdx + 1));
            } else {
                username = decodeURIComponent(credsPart);
                password = "";
            }
        } else {
            addrPort = mainPart;
            username = "";
            password = "";
        }
        
        // Split at ":" for ip and port
        var ipPort = addrPort.split(":");
        recorderIp = (ipPort[0] || "").trim();
        var explicitPort = (ipPort.length > 1) ? parseInt(ipPort[1]) : 0;

        // Resolve all ports from JSON
        sdkPort = explicitPort > 0 ? explicitPort : 8000;
        recorderPort = sdkPort;
        httpPort = 80;
        rtspPort = 554;
        rtspTransport = "";
        isRemoteRecorder = false;
        recorderDisablePtz = false;
        cameraDisablePtz = false;
        try {
            var jsonStr2 = rootWindow.hikvisionRecordersJson;
            if (jsonStr2) {
                var recordersList2 = JSON.parse(jsonStr2);
                for (var j = 0; j < recordersList2.length; ++j) {
                    var rec2 = recordersList2[j];
                    var recIp2 = (rec2.ip || "").trim();
                    var cleanRecIp2 = recIp2.split(":")[0];
                    if (recIp2 === recorderIp || cleanRecIp2 === recorderIp) {
                        sdkPort = parseInt(rec2.sdkPort || rec2.port) || explicitPort || 8000;
                        recorderPort = sdkPort;
                        httpPort = parseInt(rec2.httpPort || (rec2.port == 8000 ? 80 : rec2.port)) || 80;
                        rtspPort = parseInt(rec2.rtspPort) || 554;
                        rtspTransport = rec2.rtspTransport || "";
                        isRemoteRecorder = !!rec2.remoteRecorder;
                        recorderDisablePtz = !!rec2.disablePtz;
                        if (rec2.cameras) {
                            for (var cj = 0; cj < rec2.cameras.length; ++cj) {
                                if (rec2.cameras[cj] && parseInt(rec2.cameras[cj].channelId) === channelId) {
                                    cameraDisablePtz = !!rec2.cameras[cj].disablePtz;
                                    break;
                                }
                            }
                        }
                        if (!username && rec2.username) username = rec2.username;
                        if (!password && rec2.password) password = rec2.password;
                        break;
                    }
                }
            }
        } catch (e2) {
            console.log("[Player QML Error] Failed to resolve recorder ports from JSON:", e2);
        }
    }

    Connections {
        target: (typeof HikvisionManager !== "undefined") ? HikvisionManager : null
        function onRtspPortChecked(ip, port, open) {
            if (root.isHikvision && ip === root.recorderIp && port === (root.rtspPort || 554)) {
                root.rtspPortUnreachable = !open;
                if (!open) {
                    root.consecutiveSubStreamFailures = 0;
                }
                root.updateMessageText();
            }
        }
    }

    Connections {
        target: (typeof rootWindow !== "undefined") ? rootWindow : null
        function onHikvisionRecordersJsonChanged() {
            if (root.isHikvision || String(root.source).indexOf("rtsp://") === 0) {
                updateSource();
                Qt.callLater(refreshPtzCapability);
            }
        }
    }

    SnapshotSavedDialog {
        id: localSnapshotSavedDialog
    }
}
