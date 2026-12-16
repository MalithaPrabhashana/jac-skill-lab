impl Arcade.advance(pad: Pad, dt: float) {
    self.clock += dt;
    match self.screen {
        case Screen.TITLE:
            if pad.start {
                self.start_game();
            }
        case Screen.PLAYING:
            if pad.pause {
                self.screen = Screen.PAUSED;
                return;
            }
            self.game.advance(pad, dt);
            if self.game.phase != Phase.PLAYING {
                self.finish();
            }
        case Screen.PAUSED:
            if pad.pause {
                self.screen = Screen.PLAYING;
            }
        case Screen.NAMING:
            self.type_name(pad);
        case _:
            if pad.start {
                self.start_game();
            }
    }
}

impl Arcade.start_game {
    self.game = Game();
    self.name = "";
    self.rank = -1;
    self.won = False;
    self.screen = Screen.PLAYING;
}

impl Arcade.finish {
    self.won = self.game.phase == Phase.WON;
    if self.scores.qualifies(self.game.score) {
        self.name = "";
        self.screen = Screen.NAMING;
    } else {
        self.screen = Screen.WON if self.won else Screen.OVER;
    }
}

impl Arcade.type_name(pad: Pad) {
    if pad.erase and len(self.name) > 0 {
        self.name = self.name[:-1];
    }
    for c in pad.typed.upper() {
        if len(self.name) < 3 and "A" <= c and c <= "Z" {
            self.name += c;
        }
    }
    if pad.start and len(self.name) == 3 {
        self.store_name();
    }
}

impl Arcade.store_name {
    self.rank = self.scores.add(self.name, self.game.score, self.today);
    if self.save_path != "" {
        self.scores.save(self.save_path);
    }
    self.screen = Screen.WON if self.won else Screen.OVER;
}
