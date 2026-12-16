impl keep_scores(host: any) {
    held: any = host.files.get(SCORES_FILE);
    if held {
        text: str = new(TextDecoder).decode(held);
        if text != localStorage.getItem(SCORES_KEY) {
            localStorage.setItem(SCORES_KEY, text);
        }
    }
}

impl start {
    style: any = document.createElement("style");
    style.textContent = PAGE_STYLE;
    document.head.appendChild(style);
    canvas: any = document.createElement("canvas");
    canvas.id = "game";
    canvas.tabIndex = 0;
    said: any = document.createElement("p");
    said.textContent = "Arrows or WASD swim, P pauses. High scores are kept in this browser.";
    document.body.appendChild(canvas);
    document.body.appendChild(said);
    document.title = "Tidepool";
    files = await program_files("web");
    kept: any = localStorage.getItem(SCORES_KEY);
    if kept {
        saved: str = kept;
        files[SCORES_FILE] = saved.encode();
    }
    host: any = canvas_host(
        canvas,
        {
            "files": files,
            "env": {
                "TIDEPOOL_SCORES": "/" + SCORES_FILE,
                "TIDEPOOL_UTC_OFFSET": str(-int(new(Date).getTimezoneOffset())),
            },
        },
    );
    setInterval(lambda { keep_scores(host); }, 1000);
    canvas.focus();
    await run_program("web", host);
    keep_scores(host);
    said.textContent = "The game has ended. Reload the page to play again.";
}

with entry {
    await start();
}
