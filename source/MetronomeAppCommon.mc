module MetronomeAppCommon {
    const settingsTitle = "Settings";
    const vibeStrength = "Vibration Strength";
    const pulseLength = "Pulse Length";
    const bpmAdd = "BPM Step Size";
    const reset = "Reset Settings";
    const beatsPerBar = "Beats per Bar";
    const sound = "Sound";

    // Sound preset labels — used as both display text and storage values.
    const soundOff = "Off";
    const soundClick = "Click";       // built-in TONE_KEY / TONE_LOUD_BEEP
    const soundWood = "Wood";         // synthesized woodblock-ish ToneProfile
    const soundSoft = "Soft";         // synthesized soft tap ToneProfile

    const defaultBpm = 60;
    const defaultVibeStrength = 100; // %
    const defaultPulseLength = 80; // ms
    const defaultBpmAdd = 1;
    const defaultBeatsPerBar = 1;
    const defaultSoundPreset = "Off"; // matches soundOff

    const screenBacklightTimeout = 10000; // ms — interval to re-enforce backlight off
}
