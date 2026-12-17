impl two_digits(n: int) -> str {
    if n < 10 {
        return f"0{n}";
    }
    return f"{n}";
}

impl today_text -> str {
    now: any = new(Date);
    return f"{now.getFullYear()}-{two_digits(now.getMonth() + 1)}-{two_digits(now.getDate())}";
}

impl keep(host: any) {
    saved: any = host.files.get("scores.txt");
    if saved {
        try {
            localStorage.setItem("tidepool.scores", new(TextDecoder).decode(saved));
        } except Exception {}
    }
}

impl start {
    files = await program_files("web");
    try {
        kept: any = localStorage.getItem("tidepool.scores");
        if kept {
            text: str = kept;
            files["scores.txt"] = text.encode();
        }
    } except Exception {}
    host = canvas_host(
        document.getElementById("game"), {"files": files, "env": {"TIDEPOOL_TODAY": today_text()}}
    );
    window.addEventListener("pagehide", lambda (e: any) { keep(host); });
    await run_program("web", host);
    keep(host);
}

impl Page -> JsxElement {
    return <main><canvas id="game" /></main>;
}
