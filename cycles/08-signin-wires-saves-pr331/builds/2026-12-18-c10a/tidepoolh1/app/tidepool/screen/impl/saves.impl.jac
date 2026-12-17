impl score_path -> str {
    named = os.environ.get("TIDEPOOL_SCORES_FILE", "");
    if named != "" {
        return named;
    }
    home = os.environ.get("HOME", "");
    if home == "" {
        return "tidepool-scores.txt";
    }
    return os.path.join(home, ".tidepool-scores.txt");
}

impl load_board -> HighScores {
    saved = os.environ.get("TIDEPOOL_SCORES", "");
    if saved != "" {
        return decode(saved);
    }
    path = score_path();
    if not os.path.exists(path) {
        return HighScores();
    }
    with open(path) as f {
        return decode(f.read());
    }
}

impl save_board(board: HighScores) {
    try {
        with open(score_path(), "w") as f {
            f.write(board.encode() + "\n");
        }
        board.dirty = False;
    } except OSError as e {
        print("tidepool: could not save the high scores:", e);
    }
}
