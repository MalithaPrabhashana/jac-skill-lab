"""The window and its loop: the keys read into a Pad, the game stepped by the frame's time, and the frame drawn."""

import from raylib {
    BeginDrawing,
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
    SetExitKey,
    SetTargetFPS,
    SetTraceLogLevel,
    WindowShouldClose,
}

def read_pad -> Pad;

with entry:__main__ {
    SetTraceLogLevel(LOG_WARNING);
    InitWindow(960, 640, "Tidepool");
    SetExitKey(0);
    SetTargetFPS(60);
    path = scores_path();
    game = Game(board=load_board(path), board_path=path);
    while not WindowShouldClose() {
        game.advance(read_pad(), min(GetFrameTime(), 0.05));
        BeginDrawing();
        draw_game(game);
        draw_screen(game);
        EndDrawing();
    }
    CloseWindow();
}
