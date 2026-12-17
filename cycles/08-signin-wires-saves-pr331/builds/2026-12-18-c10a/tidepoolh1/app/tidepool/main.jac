"""Where tidepool starts: it opens the window, reads the keys, steps the game, keeps scores and draws."""

import datetime;
import from raylib {
    CloseWindow,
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

with entry:__main__ {
    SetTraceLogLevel(LOG_WARNING);
    InitWindow(int(WIDTH), int(HEIGHT), "Tidepool");
    SetTargetFPS(60);
    game = Game(today=datetime.date.today().isoformat());
    game.board = load_board();
    while not WindowShouldClose() {
        typed = "";
        code = GetCharPressed();
        while code != 0 {
            typed += chr(code);
            code = GetCharPressed();
        }
        pad = Pad(
            left=IsKeyDown(KEY_LEFT) or IsKeyDown(KEY_A),
            right=IsKeyDown(KEY_RIGHT) or IsKeyDown(KEY_D),
            up=IsKeyDown(KEY_UP) or IsKeyDown(KEY_W),
            down=IsKeyDown(KEY_DOWN) or IsKeyDown(KEY_S),
            start=IsKeyPressed(KEY_ENTER) or IsKeyPressed(KEY_KP_ENTER),
            pause=IsKeyPressed(KEY_P),
            backspace=IsKeyPressed(KEY_BACKSPACE),
            typed=typed,
        );
        game.advance(pad, GetFrameTime());
        if game.board.dirty {
            save_board(game.board);
        }
        draw_frame(game);
    }
    CloseWindow();
}
