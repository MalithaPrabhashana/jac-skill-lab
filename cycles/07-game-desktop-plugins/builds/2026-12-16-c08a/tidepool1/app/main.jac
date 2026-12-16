"""Where Tidepool starts: the window, the keys read into a Pad, the screens stepped and drawn each frame."""

import from datetime { date }
import from raylib {
    BLACK,
    BeginDrawing,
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

def read_pad -> Pad;

with entry:__main__ {
    SetTraceLogLevel(LOG_WARNING);
    InitWindow(960, 640, "Tidepool");
    SetTargetFPS(60);
    path = scores_path();
    arcade = Arcade(scores=Scores.load(path), save_path=path, today=date.today().isoformat());
    while not WindowShouldClose() {
        arcade.advance(read_pad(), GetFrameTime());
        BeginDrawing();
        ClearBackground(BLACK);
        draw_frame(arcade);
        EndDrawing();
    }
    CloseWindow();
}
