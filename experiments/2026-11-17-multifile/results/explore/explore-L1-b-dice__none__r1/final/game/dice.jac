enum Face {
    ONE = 1,
    TWO = 2,
    THREE = 3,
    FOUR = 4,
    FIVE = 5,
    SIX = 6
}

def faces_from_ints(values: list[int]) -> list[Face] {
    return [Face(v) for v in values];
}

def score_roll(faces: list[Face]) -> int {
    if len(faces) == 3 and faces[0] == faces[1] and faces[1] == faces[2] {
        return 100 * faces[0].value;
    }
    total = 0;
    for f in faces {
        total += f.value;
    }
    return total;
}
