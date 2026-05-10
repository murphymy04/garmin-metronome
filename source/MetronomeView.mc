import Toybox.Graphics;
import Toybox.WatchUi;

class MetronomeView extends WatchUi.View {

    var app;

    function initialize() {
        View.initialize();
        app = getApp();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.MainLayout(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
        app.getController().startMetronome();
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Call the parent onUpdate function to redraw the layout
        updateBpmLabel();
        View.onUpdate(dc);
        var centerX = dc.getWidth() / 2;
        var centerY = dc.getHeight() / 2;
        var bottomY = dc.getHeight() - 15;
        var rightX = dc.getWidth() - 15;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);

        // Down-pointing arrow at bottom — indicates the settings menu (swipe up).
        var downArrow = [
            [centerX - 15, bottomY - 15],
            [centerX + 15, bottomY - 15],
            [centerX,      bottomY]
        ];
        dc.fillPolygon(downArrow);

        // Right-pointing arrow on right edge — indicates the tap tempo screen.
        var rightArrow = [
            [rightX - 15, centerY - 15],
            [rightX - 15, centerY + 15],
            [rightX,      centerY]
        ];
        dc.fillPolygon(rightArrow);
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
        app.getController().stopMetronome();
    }

    private function updateBpmLabel() {
        var label = findDrawableById("bpmLabel") as WatchUi.Text;
        if (label != null) {
            label.setText("BPM: " + app.getController().getBpm());
        }
    }

}
