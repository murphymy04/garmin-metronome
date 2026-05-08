import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class MetronomeSettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    var app;

    function initialize() {
        Menu2InputDelegate.initialize();
        app = getApp();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var itemId = item.getId();
        var ctrl = app.getController();
        if (itemId == :one) { // beats per bar
            var menu = new WatchUi.Menu2(null);
            menu.setTitle(MetronomeAppCommon.beatsPerBar);
            for (var i=1; i<=16; i++) {
                menu.addItem(new WatchUi.MenuItem(i.toString(), null, :beatsPerBar, null));
            }
            WatchUi.pushView(menu, new MetronomeSettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
        } 
        else if (itemId == :two) { // bpm add
            var menu = new WatchUi.Menu2(null);
            menu.setTitle(MetronomeAppCommon.bpmAdd);
            menu.addItem(new WatchUi.MenuItem("1 bpm", null, :bpmOne, null));
            menu.addItem(new WatchUi.MenuItem("5 bpm", null, :bpmTwo, null));
            WatchUi.pushView(menu, new MetronomeSettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
        }
        else if (itemId == :three) { // pulse length
            var menu = new WatchUi.Menu2(null);
            menu.setTitle(MetronomeAppCommon.pulseLength);
            menu.addItem(new WatchUi.MenuItem("50 ms", null, :pulseOne, null));
            menu.addItem(new WatchUi.MenuItem("80 ms", null, :pulseTwo, null));
            menu.addItem(new WatchUi.MenuItem("100 ms", null, :pulseThree, null));
            WatchUi.pushView(menu, new MetronomeSettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
        }
        else if (itemId == :four) { // vibe strength
            var menu = new WatchUi.Menu2(null);
            menu.setTitle(MetronomeAppCommon.vibeStrength);
            menu.addItem(new WatchUi.MenuItem("60%", null, :vibeOne, null));
            menu.addItem(new WatchUi.MenuItem("75%", null, :vibeTwo, null));
            menu.addItem(new WatchUi.MenuItem("100%", null, :vibeThree, null));
            WatchUi.pushView(menu, new MetronomeSettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
        }
        else if (itemId == :sound) { // sound preset
            var menu = new WatchUi.Menu2(null);
            menu.setTitle(MetronomeAppCommon.sound);
            menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.soundOff, null, :soundOff, null));
            menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.soundClick, null, :soundClick, null));
            menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.soundWood, null, :soundWood, null));
            menu.addItem(new WatchUi.MenuItem(MetronomeAppCommon.soundSoft, null, :soundSoft, null));
            WatchUi.pushView(menu, new MetronomeSettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
        }
        else if (itemId == :five) { // reset settings
            ctrl.resetSettings();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        else {
            // Sub-selection: save the chosen value, pop only the submenu,
            // and refresh the corresponding sub-label on the parent settings menu.
            var parentId = null;
            var newSubLabel = null;

            if (itemId == :vibeOne) {
                ctrl.saveVibeStrength(60);
            }
            else if (itemId == :vibeTwo) {
                ctrl.saveVibeStrength(75);
            }
            else if (itemId == :vibeThree) {
                ctrl.saveVibeStrength(100);
            }
            else if (itemId == :pulseOne) {
                ctrl.savePulseLength(50);
            }
            else if (itemId == :pulseTwo) {
                ctrl.savePulseLength(80);
            }
            else if (itemId == :pulseThree) {
                ctrl.savePulseLength(100);
            }
            else if (itemId == :bpmOne) {
                ctrl.saveBpmAdd(1);
            }
            else if (itemId == :bpmTwo) {
                ctrl.saveBpmAdd(5);
            }
            else if (itemId == :beatsPerBar) {
                ctrl.saveBeatsPerBar(item.getLabel().toNumber());
            }
            else if (itemId == :soundOff) {
                ctrl.saveSoundPreset(MetronomeAppCommon.soundOff);
            }
            else if (itemId == :soundClick) {
                ctrl.saveSoundPreset(MetronomeAppCommon.soundClick);
            }
            else if (itemId == :soundWood) {
                ctrl.saveSoundPreset(MetronomeAppCommon.soundWood);
            }
            else if (itemId == :soundSoft) {
                ctrl.saveSoundPreset(MetronomeAppCommon.soundSoft);
            }

            if (itemId == :vibeOne || itemId == :vibeTwo || itemId == :vibeThree) {
                parentId = :four;
                newSubLabel = ctrl.getVibeStrength();
            }
            else if (itemId == :pulseOne || itemId == :pulseTwo || itemId == :pulseThree) {
                parentId = :three;
                newSubLabel = ctrl.getPulseLength();
            }
            else if (itemId == :bpmOne || itemId == :bpmTwo) {
                parentId = :two;
                newSubLabel = ctrl.getBpmAdd();
            }
            else if (itemId == :beatsPerBar) {
                parentId = :one;
                newSubLabel = ctrl.getBeatsPerBar();
            }
            else if (itemId == :soundOff || itemId == :soundClick
                  || itemId == :soundWood || itemId == :soundSoft) {
                parentId = :sound;
                newSubLabel = ctrl.getSoundPreset();
            }

            WatchUi.popView(WatchUi.SLIDE_RIGHT);

            var settingsMenu = app.settingsMenu;
            if (settingsMenu != null && parentId != null) {
                var idx = settingsMenu.findItemById(parentId);
                if (idx != null && idx >= 0) {
                    var parentItem = settingsMenu.getItem(idx);
                    if (parentItem != null) {
                        parentItem.setSubLabel(newSubLabel);
                    }
                }
                WatchUi.requestUpdate();
            }
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
