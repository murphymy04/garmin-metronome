import Toybox.Attention;
import Toybox.Lang;
import Toybox.WatchUi;

class MetronomeDelegate extends WatchUi.BehaviorDelegate {

    var app;

    function initialize() {
        BehaviorDelegate.initialize();
        app = getApp();
    }

    function onPlusBtn() as Boolean {
        app.getController().updateBpm(true);
        return true;
    }

    function onMinusBtn() as Boolean {
        app.getController().updateBpm(false);
        return true;
    }

    function onKey(keyEvent as KeyEvent) as Boolean {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_UP || key == WatchUi.KEY_UP_LEFT || key == WatchUi.KEY_UP_RIGHT) {
            app.getController().updateBpm(true);
            WatchUi.requestUpdate();
        }
        else if (key == WatchUi.KEY_DOWN || key == WatchUi.KEY_DOWN_LEFT || key == WatchUi.KEY_DOWN_RIGHT) {
            app.getController().updateBpm(false);
            WatchUi.requestUpdate();
        }
        else if (key == WatchUi.KEY_ENTER) {
            var tapView = new MetronomeTapTempoView();
            WatchUi.pushView(tapView, new MetronomeTapTempoDelegate(tapView), WatchUi.SLIDE_LEFT);
        }
        return true;
    }

    function onSwipe(swipeEvent as SwipeEvent) as Boolean {
        var dir = swipeEvent.getDirection();
        if (dir == WatchUi.SWIPE_UP) {
            return onMenu();
        }
        else if (dir == WatchUi.SWIPE_RIGHT) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        else if (dir == WatchUi.SWIPE_LEFT) {
            var tapView = new MetronomeTapTempoView();
            WatchUi.pushView(tapView, new MetronomeTapTempoDelegate(tapView), WatchUi.SLIDE_LEFT);
            return true;
        }
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onMenu() as Boolean {
        var ctrl = app.getController();
        ctrl.stopMetronome();
        var menu = new WatchUi.Menu2(null);
        menu.setTitle(MetronomeAppCommon.settingsTitle);
        menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.beatsPerBar, ctrl.getBeatsPerBar(), :one, null));
        menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.bpmAdd, ctrl.getBpmAdd(), :two, null));
        menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.pulseLength, ctrl.getPulseLength(), :three, null));
        menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.vibeStrength, ctrl.getVibeStrength(), :four, null));
        if (Attention has :playTone) {
            menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.sound, ctrl.getSoundPreset(), :sound, null));
        }
        menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.reset, null, :five, null));

        app.settingsMenu = menu;
        WatchUi.pushView(menu, new MetronomeSettingsMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

}