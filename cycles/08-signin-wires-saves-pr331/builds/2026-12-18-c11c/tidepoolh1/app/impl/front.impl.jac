impl keep(host: any) {
    scores: any = host.files.get("tidepool-scores.txt");
    if scores {
        try {
            localStorage.setItem("tidepool-scores.txt", new(TextDecoder).decode(scores));
        } except Exception as e {
            console.log("could not keep the high scores");
        }
    }
}

impl start {
    document.title = "Tidepool";
    files = await program_files("web");
    try {
        kept: any = localStorage.getItem("tidepool-scores.txt");
        if kept {
            text: str = kept;
            files["tidepool-scores.txt"] = text.encode();
        }
    } except Exception as e {
        console.log("the high scores could not be read");
    }
    host = canvas_host(document.getElementById("game"), {"files": files});
    window.addEventListener("pagehide", lambda (e: any) { keep(host); });
    window.setInterval(
        lambda -> any {
            keep(host);
            return None;
        },
        1000,
    );
    await run_program("web", host);
    keep(host);
    document.getElementById("said").textContent = "Thanks for playing.";
}

impl Page -> JsxElement {
    return <main><canvas id="game" /><p id="said" /></main>;
}
