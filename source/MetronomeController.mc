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
    hidden var soundPreset;
    hidden var currentBeat = -1;

    function initialize() {
        var bpmStore = Storage.getValue("bpm");
        var vibeStrengthStore = Storage.getValue("vibeStrength");
        var pulseLengthStore = Storage.getValue("pulseLength");
        var bpmAddStore = Storage.getValue("bpmAdd");
        var beatsPerBarStore = Storage.getValue("beatsPerBar");
        var soundPresetStore = Storage.getValue("soundPreset");

        bpm = (bpmStore == null) ? MetronomeAppCommon.defaultBpm : bpmStore;
        vibeStrength = (vibeStrengthStore == null) ? MetronomeAppCommon.defaultVibeStrength : vibeStrengthStore;
        pulseLength = (pulseLengthStore == null) ? MetronomeAppCommon.defaultPulseLength : pulseLengthStore;
        bpmAdd = (bpmAddStore == null) ? MetronomeAppCommon.defaultBpmAdd : bpmAddStore;
        beatsPerBar = (beatsPerBarStore == null) ? MetronomeAppCommon.defaultBeatsPerBar : beatsPerBarStore;

        if (soundPresetStore != null) {
            soundPreset = soundPresetStore;
        } else {
            // Migrate from earlier soundEnabled boolean if present
            var legacyEnabled = Storage.getValue("soundEnabled");
            if (legacyEnabled == true) {
                soundPreset = MetronomeAppCommon.soundClick;
                Storage.setValue("soundPreset", soundPreset);
            } else {
                soundPreset = MetronomeAppCommon.defaultSoundPreset;
            }
        }

        if (!soundPreset.equals(MetronomeAppCommon.soundOff)
                && !soundPreset.equals(MetronomeAppCommon.soundClick)
                && !soundPreset.equals(MetronomeAppCommon.soundWood)
                && !soundPreset.equals(MetronomeAppCommon.soundSoft)) {
            soundPreset = MetronomeAppCommon.defaultSoundPreset;
            Storage.setValue("soundPreset", soundPreset);
        }
    }

    function onBeat() as Void {
        var hasVibrate = (Attention has :vibrate);
        var soundIsOff = soundPreset.equals(MetronomeAppCommon.soundOff);
        var hasTone = !soundIsOff && (Attention has :playTone);
        if (!hasVibrate && !hasTone) { return; }

        currentBeat = (currentBeat + 1) % beatsPerBar;
        var isAccent = (currentBeat == 0);

        if (hasVibrate) {
            // Accentuate the first beat of each bar
            var strength = isAccent ? vibeStrength : vibeStrength - 40;
            var length = isAccent ? pulseLength + 60 : pulseLength;
            Attention.vibrate([new Attention.VibeProfile(strength, length)]);
        }

        if (hasTone) {
            playPresetTone(isAccent);
        }
    }

    private function playPresetTone(isAccent as Boolean) as Void {
        if (soundPreset.equals(MetronomeAppCommon.soundClick)) {
            Attention.playTone(isAccent ? Attention.TONE_LOUD_BEEP : Attention.TONE_KEY);
        }
        else if (soundPreset.equals(MetronomeAppCommon.soundWood)) {
            // Three-segment click: high-frequency attack in the 3 kHz range
            // (where human hearing is most sensitive, so it reads as louder),
            // followed by a mid-range body, then a brief lower tail. Higher
            // pitch on the downbeat for the accent.
            var profile = isAccent
                ? [new Attention.ToneProfile(3500, 12),
                   new Attention.ToneProfile(2500, 10),
                   new Attention.ToneProfile(1800, 10)]
                : [new Attention.ToneProfile(3000, 12),
                   new Attention.ToneProfile(2000, 10),
                   new Attention.ToneProfile(1500, 10)];
            Attention.playTone({:toneProfile => profile});
        }
        else if (soundPreset.equals(MetronomeAppCommon.soundSoft)) {
            var profile = isAccent
                ? [new Attention.ToneProfile(1800, 12)]
                : [new Attention.ToneProfile(1500, 10)];
            Attention.playTone({:toneProfile => profile});
        }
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

    function getSoundPreset() as String {
        return soundPreset;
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

    function saveSoundPreset(preset as String) as Void {
        soundPreset = preset;
        Storage.setValue("soundPreset", preset);
    }

    function resetSettings() {
        bpm = MetronomeAppCommon.defaultBpm;
        saveBpm();
        saveVibeStrength(MetronomeAppCommon.defaultVibeStrength);
        savePulseLength(MetronomeAppCommon.defaultPulseLength);
        saveBpmAdd(MetronomeAppCommon.defaultBpmAdd);
        saveBeatsPerBar(MetronomeAppCommon.defaultBeatsPerBar);
        saveSoundPreset(MetronomeAppCommon.defaultSoundPreset);
    }

    private function updateInterval() {
        interval = (60000.0 / bpm).toNumber();
    }
}