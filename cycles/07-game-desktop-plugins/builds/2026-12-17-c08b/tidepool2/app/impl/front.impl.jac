impl Page -> JsxElement {
    return <main class="stage">
        <canvas id="game" tabindex="0" />
        <p
            class="hint"
        >Arrows or WASD to swim, P to pause, Enter to start. Click the pool if the keys do nothing.</p>
        <p id="said" class="said" />
    </main>;
}

impl stored -> str {
    text: any = localStorage.getItem(STORE_KEY);
    if text is None or text is JsNull {
        return "";
    }
    return str(text);
}

impl keep_scores(host: any) {
    last = stored();
    reader: any = new(window.TextDecoder);
    def check {
        data: any = host.files.get(SCORE_FILE);
        if data is None {
            return;
        }
        text = str(reader.decode(data));
        if text != last {
            localStorage.setItem(STORE_KEY, text);
            last = text;
        }
    }
    setInterval(check, 1000);
    window.addEventListener("pagehide", check);
}

impl start {
    files = await program_files("web");
    saved = stored();
    if saved {
        files[SCORE_FILE] = saved.encode();
    }
    offset = -int(new(window.Date).getTimezoneOffset());
    host: any = canvas_host(
        document.getElementById("game"),
        {
            "files": files,
            "env": {"TIDEPOOL_SCORES": SCORE_FILE, "TIDEPOOL_UTC_OFFSET": str(offset)},
        },
    );
    keep_scores(host);
    try {
        await run_program("web", host);
        document.getElementById("said").textContent = "Thanks for playing Tidepool.";
    } except Exception as e {
        document.getElementById("said").textContent = f"The game stopped: {e}";
    }
}
