import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class MetronomeTapTempoView extends WatchUi.View {

    // Rolling window of recent tap timestamps (ms). Older entries get
    // discarded once we exceed MAX_TAPS or after a long pause.
    hidden var taps as Array<Number> = [];
    hidden var calculatedBpm as Number? = null;

    // Algorithm tuning:
    //  - keep at most MAX_TAPS timestamps (more = smoother avg, slower to react)
    //  - if the user pauses longer than MAX_GAP_MS, treat the next tap as a fresh start
    //  - clamp displayed BPM to the same range the controller accepts so the user
    //    never sees a number on this screen that won't actually get applied
    const MAX_TAPS = 8;
    const MAX_GAP_MS = 2500;

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.TapTempoLayout(dc));
    }

    function recordTap() as Void {
        var now = System.getTimer();

        // Long pause = the user is starting over. Drop history.
        var n = taps.size();
        if (n > 0 && (now - taps[n - 1]) > MAX_GAP_MS) {
            taps = [];
            calculatedBpm = null;
        }

        taps.add(now);

        // Cap the window to MAX_TAPS by dropping the oldest entry.
        if (taps.size() > MAX_TAPS) {
            taps = taps.slice(taps.size() - MAX_TAPS, taps.size());
        }

        // Need at least two taps to form an interval.
        if (taps.size() >= 2) {
            var span = taps[taps.size() - 1] - taps[0];
            var intervals = taps.size() - 1;
            var avgIntervalMs = span.toFloat() / intervals;
            if (avgIntervalMs > 0) {
                var bpm = (60000.0 / avgIntervalMs).toNumber();
                if (bpm < MetronomeAppCommon.minBpm) { bpm = MetronomeAppCommon.minBpm; }
                if (bpm > MetronomeAppCommon.maxBpm) { bpm = MetronomeAppCommon.maxBpm; }
                calculatedBpm = bpm;
            }
        }
    }

    // Push the tapped tempo into the controller. No-op if the user
    // didn't tap enough to compute one.
    function applyTempo() as Void {
        if (calculatedBpm != null) {
            getApp().getController().setBpm(calculatedBpm);
        }
    }

    function onUpdate(dc as Dc) as Void {
        updateLabels();
        View.onUpdate(dc);
    }

    private function updateLabels() as Void {
        var bpmLabel = findDrawableById("tapTempoBpm") as WatchUi.Text;
        if (bpmLabel != null) {
            var bpmText = (calculatedBpm != null)
                ? "BPM: " + calculatedBpm.toString()
                : "BPM: --";
            bpmLabel.setText(bpmText);
        }

        var hintLabel = findDrawableById("tapTempoHint") as WatchUi.Text;
        if (hintLabel != null) {
            var hintText;
            if (taps.size() == 0) {
                hintText = "Tap to start";
            } else if (taps.size() < 2) {
                hintText = "Keep tapping...";
            } else {
                hintText = "Taps: " + taps.size().toString();
            }
            hintLabel.setText(hintText);
        }
    }
}

class MetronomeTapTempoDelegate extends WatchUi.BehaviorDelegate {

    hidden var view as MetronomeTapTempoView;

    function initialize(view as MetronomeTapTempoView) {
        BehaviorDelegate.initialize();
        self.view = view;
    }

    // Touch tap anywhere on screen.
    function onTap(clickEvent as ClickEvent) as Boolean {
        view.recordTap();
        WatchUi.requestUpdate();
        return true;
    }

    // SELECT/ENTER button on non-touch devices.
    function onSelect() as Boolean {
        view.recordTap();
        WatchUi.requestUpdate();
        return true;
    }

    function onBack() as Boolean {
        view.applyTempo();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onSwipe(swipeEvent as SwipeEvent) as Boolean {
        if (swipeEvent.getDirection() == WatchUi.SWIPE_RIGHT) {
            view.applyTempo();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }
}
