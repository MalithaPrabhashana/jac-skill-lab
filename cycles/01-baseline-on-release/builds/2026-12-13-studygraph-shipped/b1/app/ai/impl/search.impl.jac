impl words_of(text: str) -> list[str] {
    words: list[str] = [];
    for word in re.findall(r"\w+", text.lower()) {
        if len(word) < 2 or word in COMMON {
            continue;
        }
        words.append(word[:-1] if len(word) > 3 and word.endswith("s") else word);
    }
    return words;
}

impl NoteSearch.postinit {
    self.bags = [set(words_of(p.note_title + " " + p.text)) for p in self.passages];
}

impl NoteSearch.ranked(query: str, most: int) -> list[Passage] {
    wanted = set(words_of(query));
    scored: list[tuple[float, int]] = [];
    for (i, bag) in enumerate(self.bags) {
        score = 0.0;
        for word in wanted {
            if word in bag {
                score += math.log(1.0 + len(self.bags) / len([b for b in self.bags if word in b]));
            }
        }
        if score > 0.0 {
            scored.append((-score, i));
        }
    }
    return [self.passages[i] for (_, i) in sorted(scored)[:most]];
}

impl NoteSearch.search_notes(query: str) -> list[Passage] {
    return self.ranked(query, 8);
}
