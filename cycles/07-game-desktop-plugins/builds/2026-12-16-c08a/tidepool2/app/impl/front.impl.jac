impl Page -> JsxElement {
    return <main class="pool">
        <canvas id="game" tabindex="0" />
        <p class="keys">Arrows or WASD swim · P pauses · Enter starts</p>
        <p id="said" class="said" />
    </main>;
}

impl keep_scores(host: any, last: str) -> str {
    held: any = host.files.get(SCORES_AT);
    if not held {
        return last;
    }
    text: str = new(TextDecoder).decode(held);
    if text != last {
        localStorage.setItem(STORE_KEY, text);
    }
    return text;
}

impl start {
    canvas: any = document.getElementById("game");
    said: any = document.getElementById("said");
    files = await program_files("web");
    kept: str = localStorage.getItem(STORE_KEY) or "";
    if kept != "" {
        files[SCORES_AT] = kept.encode();
    }
    host: any = canvas_host(canvas, {"files": files});
    last = kept;
    def save {
        last = keep_scores(host, last);
    }
    setInterval(save, 500);
    canvas.focus();
    try {
        await run_program("web", host);
        save();
        said.textContent = "Thanks for playing. Reload the page to play again.";
    } except Exception as e {
        said.textContent = f"The game stopped: {e}";
    }
}
