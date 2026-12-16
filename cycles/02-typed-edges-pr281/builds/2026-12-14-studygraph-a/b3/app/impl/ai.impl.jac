impl difficulty_text(d: Difficulty) -> str {
    if d == Difficulty.EASY {
        return "easy";
    }
    if d == Difficulty.HARD {
        return "hard";
    }
    return "medium";
}

impl kind_text(k: RelationKind) -> str {
    if k == RelationKind.IS_PREREQUISITE_OF {
        return "prerequisite_of";
    }
    if k == RelationKind.IS_PART_OF {
        return "part_of";
    }
    return "related_to";
}
