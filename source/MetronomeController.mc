import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MetronomeController {
    hidden var bpm;
    hidden var vibeStrength;
    hidden var pulseLength;
    hidden var beatTimer;
    hidden var backlightTimer;
    hidden var interval = 1000; // ms
    hidden var bpmAdd;
    hidden var beatsPerBar;
    hidden var currentBeat = -1;

    function initialize() {
        var bpmStore = Storage.getValue("bpm");
        var vibeStrengthStore = Storage.getValue("vibeStrength");
        var pulseLengthStore = Storage.getValue("pulseLength");
        var bpmAddStore = Storage.getValue("bpmAdd");
        var beatsPerBarStore = Storage.getValue("beatsPerBar");

        bpm = (bpmStore == null) ? MetronomeAppCommon.defaultBpm : bpmStore;
        vibeStrength = (vibeStrengthStore == null) ? MetronomeAppCommon.defaultVibeStrength : vibeStrengthStore;
        pulseLength = (pulseLengthStore == null) ? MetronomeAppCommon.defaultPulseLength : pulseLengthStore;
        bpmAdd = (bpmAddStore == null) ? MetronomeAppCommon.defaultBpmAdd : bpmAddStore;
        beatsPerBar = (beatsPerBarStore == null) ? MetronomeAppCommon.defaultBeatsPerBar : beatsPerBarStore;
    }

    function onBeat() as Void {
        if (!(Attention has :vibrate)) { return; }

        currentBeat = (currentBeat + 1) % beatsPerBar;

        // Accentuate the first beat of each bar
        var strength = (currentBeat == 0) ? vibeStrength : vibeStrength - 40;
        var length = (currentBeat == 0) ? pulseLength + 60 : pulseLength;

        Attention.vibrate([new Attention.VibeProfile(strength, length)]);
    }

    function startMetronome() {
        updateInterval();
        if (beatTimer != null) {
            beatTimer.stop();
        }

        beatTimer = new Timer.Timer();
        currentBeat = -1;
        beatTimer.start(method(:onBeat), interval, true);
        startBacklightTimer();
    }

    function stopMetronome() {
        if (beatTimer != null) {
            beatTimer.stop();
            beatTimer = null;
        }
        stopBacklightTimer();
    }

    function turnOffBacklight() as Void {
        Attention.backlight(false);
    }

    function startBacklightTimer() {
        if (backlightTimer != null) {
            backlightTimer.stop();
        }

        backlightTimer = new Timer.Timer();
        backlightTimer.start(method(:turnOffBacklight), MetronomeAppCommon.screenBacklightTimeout, true);
    }

    function stopBacklightTimer() {
        if (backlightTimer != null) {
            backlightTimer.stop();
            backlightTimer = null;
        }
    }

    function updateBpm(add as Boolean) as Void {
        if (add) {
            if ((bpm + bpmAdd) <= MetronomeAppCommon.maxBpm) { // upper bound
                bpm += bpmAdd;
            }
        }
        else {
            if ((bpm - bpmAdd) >= MetronomeAppCommon.minBpm) { // lower bound
                bpm -= bpmAdd;
            }
        }
        startMetronome();
    }

    function getBpm() as String {
        return bpm.toString();
    }

    function getVibeStrength() as String {
        return vibeStrength.toString() + "%";
    }

    function getPulseLength() as String {
        return pulseLength.toString() + " ms";
    }

    function getBpmAdd() as String {
        return bpmAdd.toString() + " bpm";
    }

    function getBeatsPerBar() as String {
        return beatsPerBar.toString();
    }

    function saveBpm() {
        Storage.setValue("bpm", bpm);
    }

    // Set BPM to an absolute value, clamping to the supported range.
    // Caller is responsible for restarting the metronome if it should resume.
    function setBpm(newBpm as Number) as Void {
        if (newBpm < MetronomeAppCommon.minBpm) { newBpm = MetronomeAppCommon.minBpm; }
        if (newBpm > MetronomeAppCommon.maxBpm) { newBpm = MetronomeAppCommon.maxBpm; }
        bpm = newBpm;
        updateInterval();
        saveBpm();
    }

    function saveVibeStrength(newVibeStrength) {
        vibeStrength = newVibeStrength;
        Storage.setValue("vibeStrength", vibeStrength);
    }

    function savePulseLength(newPulseLength) {
        pulseLength = newPulseLength;
        Storage.setValue("pulseLength", pulseLength);
    }

    function saveBpmAdd(newBpmAdd) {
        bpmAdd = newBpmAdd;
        Storage.setValue("bpmAdd", bpmAdd);
    }

    function saveBeatsPerBar(newBeatsPerBar) {
        beatsPerBar = newBeatsPerBar;
        Storage.setValue("beatsPerBar", beatsPerBar);
    }

    function resetSettings() {
        bpm = MetronomeAppCommon.defaultBpm;
        saveBpm();
        saveVibeStrength(MetronomeAppCommon.defaultVibeStrength);
        savePulseLength(MetronomeAppCommon.defaultPulseLength);
        saveBpmAdd(MetronomeAppCommon.defaultBpmAdd);
        saveBeatsPerBar(MetronomeAppCommon.defaultBeatsPerBar);
    }

    private function updateInterval() {
        interval = (60000.0 / bpm).toNumber();
    }
}