import from game.dice { Face, to_faces, score_roll }

with entry:__main__ {
    rolls: list[list[int]] = [
        [2, 2, 2],
        [1, 2, 3],
        [5, 5, 5],
        [6, 1, 2]
    ];

    for roll in rolls {
        faces: list[Face] = to_faces(roll);
        score: int = score_roll(faces);
        print(f"Roll {roll} -> score {score}");
    }
}
