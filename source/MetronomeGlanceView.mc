import Toybox.Application;
import Toybox.Graphics;
import Toybox.System;
import Toybox.WatchUi;

(:glance)
class MetronomeGlanceView extends WatchUi.GlanceView {

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc) {
        var bpm = Storage.getValue("bpm");
        if (bpm == null) { bpm = 60; }
        var text = "BPM: " + bpm.toString();
        dc.setColor(0xffffff, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth()/3, dc.getHeight()/2, Graphics.FONT_SMALL, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
