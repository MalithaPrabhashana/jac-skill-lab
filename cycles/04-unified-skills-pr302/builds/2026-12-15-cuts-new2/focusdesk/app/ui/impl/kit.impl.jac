impl now_seconds -> float {
    return Date.now() / 1000.0;
}

impl clock_text(seconds: float) -> str {
    whole = max(0, int(seconds + 0.999));
    return f"{whole // 60:02d}:{whole % 60:02d}";
}

impl span_text(seconds: int) -> str {
    if seconds <= 0 {
        return "0m";
    }
    mins = max(1, (seconds + 30) // 60);
    if mins < 60 {
        return f"{mins}m";
    }
    return f"{mins // 60}h {mins % 60:02d}m";
}

impl day_starts -> list[float] {
    today: any = new(Date);
    starts: list[float] = [];
    for back in range(6, -1, -1) {
        d: any = new(Date, today.getFullYear(), today.getMonth(), today.getDate() - back);
        starts.append(d.getTime() / 1000.0);
    }
    return starts;
}

impl today_start -> float {
    return day_starts()[-1];
}

impl time_of(ts: float) -> str {
    d: any = new(Date, ts * 1000.0);
    return d.toLocaleTimeString([], {"hour": "2-digit", "minute": "2-digit"});
}

impl weekday_of(ts: float) -> str {
    d: any = new(Date, ts * 1000.0);
    return d.toLocaleDateString([], {"weekday": "short"});
}

impl unlock_audio {
    if audio is None {
        ctor: any = getattr(window, "AudioContext", None);
        if ctor is None {
            ctor = getattr(window, "webkitAudioContext", None);
        }
        if ctor is None {
            return;
        }
        audio = new(ctor);
    }
    if audio.state == "suspended" {
        audio.resume();
    }
}

impl chime(kind: str) {
    unlock_audio();
    if audio is None {
        return;
    }
    notes = [660.0, 880.0, 1320.0] if kind == "focus_done" else [784.0, 659.0, 523.0];
    start: float = audio.currentTime + 0.05;
    for round in range(2) {
        for (i, freq) in enumerate(notes) {
            at = start + round * 1.0 + i * 0.22;
            osc: any = audio.createOscillator();
            gain: any = audio.createGain();
            osc.type = "sine";
            osc.frequency.value = freq;
            gain.gain.setValueAtTime(0.0001, at);
            gain.gain.exponentialRampToValueAtTime(0.35, at + 0.02);
            gain.gain.exponentialRampToValueAtTime(0.0001, at + 0.5);
            osc.connect(gain);
            gain.connect(audio.destination);
            osc.start(at);
            osc.stop(at + 0.55);
        }
    }
}
