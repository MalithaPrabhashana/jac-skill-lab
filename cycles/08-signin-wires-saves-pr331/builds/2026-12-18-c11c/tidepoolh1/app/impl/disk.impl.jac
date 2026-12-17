impl read_scores -> str {
    text = "";
    try {
        with open(SCORE_FILE) as f {
            text = f.read();
        }
    } except OSError {
        text = "";
    }
    return text;
}

impl write_scores(text: str) {
    try {
        with open(SCORE_FILE, "w") as f {
            f.write(text);
        }
    } except OSError {
        print("could not save the high scores");
    }
}
