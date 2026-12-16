"""Tidepool's window and loop: keys read into a Pad, the game stepped, high scores kept, and each frame drawn."""

import from time { time }
import from datetime { date }
import from raylib {
    BeginDrawing,
    BLACK,
    ClearBackground,
    CloseWindow,
    EndDrawing,
    GetCharPressed,
    GetFrameTime,
    InitWindow,
    IsKeyDown,
    IsKeyPressed,
    KEY_A,
    KEY_BACKSPACE,
    KEY_D,
    KEY_DOWN,
    KEY_ENTER,
    KEY_KP_ENTER,
    KEY_LEFT,
    KEY_P,
    KEY_RIGHT,
    KEY_S,
    KEY_UP,
    KEY_W,
    LOG_WARNING,
    SetTargetFPS,
    SetTraceLogLevel,
    WindowShouldClose,
}

def typed_letters -> str;
def read_pad -> Pad;
def draw_frame(game: Game);

with entry {
    SetTraceLogLevel(LOG_WARNING);
    InitWindow(int(WIDTH), int(HEIGHT), "Tidepool");
    SetTargetFPS(60);
    path = scores_path();
    game = Game(
        seed=int(time() * 1000.0), scores=load_scores(path), today=date.today().isoformat()
    );
    while not WindowShouldClose() {
        game.advance(read_pad(), GetFrameTime());
        if game.scores_dirty {
            save_scores(game.scores, path);
            game.scores_dirty = False;
        }
        BeginDrawing();
        ClearBackground(BLACK);
        draw_frame(game);
        EndDrawing();
    }
    CloseWindow();
}
