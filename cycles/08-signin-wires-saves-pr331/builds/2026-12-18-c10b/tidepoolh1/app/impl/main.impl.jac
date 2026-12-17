impl read_scores -> str {
    try {
        with open("scores.txt") as f {
            return f.read();
        }
    } except OSError {
        return "";
    }
}

impl write_scores(text: str) {
    with open("scores.txt", "w") as f {
        f.write(text);
    }
}
