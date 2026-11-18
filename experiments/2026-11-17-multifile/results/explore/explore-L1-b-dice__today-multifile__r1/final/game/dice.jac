enum Face: int {
    ONE = 1,
    TWO = 2,
    THREE = 3,
    FOUR = 4,
    FIVE = 5,
    SIX = 6
}

def to_faces(rolls: list[int]) -> list[Face] {
    return [Face(r) for r in rolls];
}

def score_roll(faces: list[Face]) -> int {
    if len(faces) == 3 and faces[0] == faces[1] and faces[1] == faces[2] {
        return 100 * int(faces[0]);
    }
    total: int = 0;
    for f in faces {
        total += int(f);
    }
    return total;
}
