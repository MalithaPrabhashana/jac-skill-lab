import from game.dice { faces_from_ints, score_roll }

with entry:__main__ {
    rolls = [[3, 3, 3], [1, 2, 6], [5, 5, 5], [4, 4, 1], [6, 6, 6]];
    for roll in rolls {
        faces = faces_from_ints(roll);
        print(roll, "->", score_roll(faces));
    }
}
