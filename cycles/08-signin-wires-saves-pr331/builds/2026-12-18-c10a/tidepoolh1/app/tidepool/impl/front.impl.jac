impl save_scores(host: any) {
    data: any = host.files.get(SCORES_FILE);
    if data is None {
        return;
    }
    text: str = new(TextDecoder).decode(data);
    if text != "" {
        localStorage.setItem(SCORES_KEY, text);
    }
}

impl start {
    canvas = document.createElement("canvas");
    canvas.id = "game";
    document.body.appendChild(canvas);
    files = await program_files("web");
    saved: any = localStorage.getItem(SCORES_KEY);
    host = canvas_host(
        canvas,
        {
            "files": files,
            "env": {"TIDEPOOL_SCORES": str(saved), "TIDEPOOL_SCORES_FILE": SCORES_FILE},
        },
    );
    setInterval(lambda { save_scores(host); }, 500);
    await run_program("web", host);
    save_scores(host);
}
