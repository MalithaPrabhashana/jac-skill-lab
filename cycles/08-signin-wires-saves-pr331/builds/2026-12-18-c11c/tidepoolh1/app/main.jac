"""The window and its loop: the keys read each frame, the session advanced by them, the frame drawn, and the scores saved."""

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
import from datetime { date }

def typed_letters -> str;

with entry:__main__ {
    SetTraceLogLevel(LOG_WARNING);
    InitWindow(int(POOL_W), int(POOL_H), "Tidepool");
    SetTargetFPS(60);
    session = Session(table=decode(read_scores()));
    today = date.today().isoformat();
    while not WindowShouldClose() {
        pad = Pad(
            left=IsKeyDown(KEY_LEFT) or IsKeyDown(KEY_A),
            right=IsKeyDown(KEY_RIGHT) or IsKeyDown(KEY_D),
            up=IsKeyDown(KEY_UP) or IsKeyDown(KEY_W),
            down=IsKeyDown(KEY_DOWN) or IsKeyDown(KEY_S),
        );
        press = Press(
            enter=IsKeyPressed(KEY_ENTER),
            pause=IsKeyPressed(KEY_P),
            backspace=IsKeyPressed(KEY_BACKSPACE),
            letters=typed_letters(),
        );
        session.update(pad, press, min(float(GetFrameTime()), 0.05), today);
        if session.changed {
            write_scores(encode(session.table));
            session.changed = False;
        }
        draw_frame(session);
    }
    CloseWindow();
}
