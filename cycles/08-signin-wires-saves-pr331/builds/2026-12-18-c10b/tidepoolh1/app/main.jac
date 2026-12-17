"""Where tidepool starts: the window, the keys read into a Pad, the screens drawn, and the best scores kept in scores.txt."""

import os;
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
    KEY_LEFT,
    KEY_P,
    KEY_RIGHT,
    KEY_S,
    KEY_UP,
    KEY_W,
    SetTargetFPS,
    WindowShouldClose,
}

def read_scores -> str;

def write_scores(text: str);

with entry:__main__ {
    InitWindow(960, 640, "Tidepool");
    SetTargetFPS(60);
    game = Game();
    game.today = os.environ.get("TIDEPOOL_TODAY", str(date.today()));
    game.load_scores(read_scores());
    while not WindowShouldClose() {
        pad = Pad(
            left=IsKeyDown(KEY_LEFT) or IsKeyDown(KEY_A),
            right=IsKeyDown(KEY_RIGHT) or IsKeyDown(KEY_D),
            up=IsKeyDown(KEY_UP) or IsKeyDown(KEY_W),
            down=IsKeyDown(KEY_DOWN) or IsKeyDown(KEY_S),
            pause_now=IsKeyPressed(KEY_P),
            enter_now=IsKeyPressed(KEY_ENTER),
            backspace_now=IsKeyPressed(KEY_BACKSPACE),
            letter=GetCharPressed(),
        );
        game.advance(pad, GetFrameTime());
        if game.dirty {
            write_scores(game.scores_text());
            game.dirty = False;
        }
        BeginDrawing();
        ClearBackground(BLACK);
        draw_pool(game.level);
        if game.phase == "title" {
            draw_title(game);
        } elif game.phase == "play" {
            draw_game(game);
            draw_hud(game);
        } elif game.phase == "name" {
            draw_name(game);
        } else {
            draw_end(game);
        }
        EndDrawing();
    }
    CloseWindow();
}
