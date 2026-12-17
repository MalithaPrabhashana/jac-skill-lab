impl Session.update(pad: Pad, press: Press, dt: float, today: str) {
    if self.screen == "title" {
        if press.enter {
            self.game = Game();
            self.screen = "play";
        }
    } elif self.screen == "play" {
        if press.pause {
            self.screen = "paused";
        } else {
            self.game.advance(pad, dt);
            if self.game.status != "playing" {
                self.finish();
            }
        }
    } elif self.screen == "paused" {
        if press.pause {
            self.screen = "play";
        }
    } elif self.screen == "name" {
        self.type_initials(press, today);
    } elif press.enter {
        self.screen = "title";
    }
}

impl Session.finish {
    self.ending = self.game.status;
    if qualifies(self.table, self.game.score) {
        self.initials = "";
        self.screen = "name";
    } else {
        self.screen = "end";
    }
}

impl Session.type_initials(press: Press, today: str) {
    for ch in press.letters {
        if len(self.initials) < 3 and ch.isalpha() {
            self.initials += ch.upper();
        }
    }
    if press.backspace and len(self.initials) > 0 {
        self.initials = self.initials[:-1];
    }
    if press.enter and len(self.initials) == 3 {
        self.table = insert(
            self.table, Score(name=self.initials, points=self.game.score, when=today)
        );
        self.changed = True;
        self.screen = "end";
    }
}
