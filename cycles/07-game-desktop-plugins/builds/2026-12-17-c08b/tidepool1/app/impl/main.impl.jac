impl read_pad -> Pad {
    letters = "";
    code = GetCharPressed();
    while code > 0 {
        if code < 128 {
            letters += chr(code);
        }
        code = GetCharPressed();
    }
    return Pad(
        left=IsKeyDown(KEY_LEFT) or IsKeyDown(KEY_A),
        right=IsKeyDown(KEY_RIGHT) or IsKeyDown(KEY_D),
        up=IsKeyDown(KEY_UP) or IsKeyDown(KEY_W),
        down=IsKeyDown(KEY_DOWN) or IsKeyDown(KEY_S),
        start=IsKeyPressed(KEY_ENTER) or IsKeyPressed(KEY_KP_ENTER),
        pause=IsKeyPressed(KEY_P),
        erase=IsKeyPressed(KEY_BACKSPACE),
        letters=letters,
    );
}
