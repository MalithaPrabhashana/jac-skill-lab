impl build_page -> any {
    document.title = "Tidepool";
    style: any = document.createElement("style");
    style.textContent = PAGE_STYLE;
    document.head.appendChild(style);
    canvas: any = document.createElement("canvas");
    canvas.id = "game";
    canvas.tabIndex = 0;
    document.body.appendChild(canvas);
    help: any = document.createElement("p");
    help.innerHTML = "<kbd>Arrows</kbd> or <kbd>WASD</kbd> swim &middot; <kbd>P</kbd> pause "
        "&middot; <kbd>Enter</kbd> start";
    document.body.appendChild(help);
    return canvas;
}

impl keep_scores(host: any) {
    saved: any = localStorage.getItem(STORE_KEY);
    def check {
        held: any = host.files.get(SCORES_FILE);
        if held {
            text: str = new(TextDecoder).decode(held);
            if text != saved {
                localStorage.setItem(STORE_KEY, text);
                saved = text;
            }
        }
    }
    setInterval(check, 500);
}

impl start {
    canvas = build_page();
    files = await program_files("web");
    kept: any = localStorage.getItem(STORE_KEY);
    if kept {
        files[SCORES_FILE] = str(kept).encode();
    }
    host: any = canvas_host(
        canvas, {"files": files, "env": {"TIDEPOOL_SCORES": "/" + SCORES_FILE}}
    );
    keep_scores(host);
    canvas.focus();
    await run_program("web", host);
}
