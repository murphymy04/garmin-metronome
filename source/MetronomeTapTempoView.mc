import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class MetronomeTapTempoView extends WatchUi.View {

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

        if (taps.size() > MAX_TAPS) {
            taps = taps.slice(taps.size() - MAX_TAPS, taps.size());
        }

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

    function onTap(clickEvent as ClickEvent) as Boolean {
        view.recordTap();
        WatchUi.requestUpdate();
        return true;
    }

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
