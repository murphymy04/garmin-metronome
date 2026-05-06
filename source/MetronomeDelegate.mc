import Toybox.Lang;
import Toybox.WatchUi;

class MetronomeDelegate extends WatchUi.BehaviorDelegate {

    var app;
    const common = new $.MetronomeAppCommon();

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
        return true;
    }

    function onSwipe(swipeEvent as SwipeEvent) as Boolean {
        if (swipeEvent.getDirection() == WatchUi.SWIPE_UP) {
            return onMenu();
        }
        else if (swipeEvent.getDirection() == WatchUi.SWIPE_RIGHT) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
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
        menu.setTitle(common.settingsTitle);
        menu.addItem(new WatchUi.MenuItem(common.beatsPerBar, ctrl.getBeatsPerBar(), :one, null));
        menu.addItem(new WatchUi.MenuItem(common.bpmAdd, ctrl.getBpmAdd(), :two, null));
        menu.addItem(new WatchUi.MenuItem(common.pulseLength, ctrl.getPulseLength(), :three, null));
        menu.addItem(new WatchUi.MenuItem(common.vibeStrength, ctrl.getVibeStrength(), :four, null));
        menu.addItem(new WatchUi.MenuItem(common.reset, null, :five, null));

        WatchUi.pushView(menu, new MetronomeSettingsMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

}