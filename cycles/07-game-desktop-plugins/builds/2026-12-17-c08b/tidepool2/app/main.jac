"""Tidepool's window and loop: the keys read into a Pad, the game stepped by the frame's time, the frame drawn."""

import os;
import from raylib {
    BeginDrawing,
    ClearBackground,
    CloseWindow,
    Color,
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
def scores_path -> str;
def draw_frame(game: Game);

with entry:__main__ {
    SetTraceLogLevel(LOG_WARNING);
    InitWindow(960, 640, "Tidepool");
    SetTargetFPS(60);
    game = Game(scores=load_scores(scores_path()));
    while not WindowShouldClose() {
        game.advance(read_pad(), GetFrameTime());
        BeginDrawing();
        ClearBackground(Color(r=0, g=0, b=0, a=255));
        draw_frame(game);
        EndDrawing();
    }
    CloseWindow();
}
