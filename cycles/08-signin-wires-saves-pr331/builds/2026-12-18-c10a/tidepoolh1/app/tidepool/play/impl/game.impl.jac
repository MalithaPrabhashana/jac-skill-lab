impl Game.postinit {
    self.jellies = self.spawn_jellies();
}

impl Game.advance(pad: Pad, dt: float) {
    if self.phase == "title" {
        if pad.start {
            self.reset();
        }
        return;
    }
    if self.phase == "over" or self.phase == "won" {
        if pad.start {
            self.phase = "title";
        }
        return;
    }
    if self.phase == "entering" {
        self.type_name(pad);
        return;
    }
    if self.phase == "paused" {
        if pad.pause {
            self.phase = "playing";
        }
        return;
    }
    if pad.pause {
        self.phase = "paused";
        return;
    }
    dx = (1.0 if pad.right else 0.0) - (1.0 if pad.left else 0.0);
    dy = (1.0 if pad.down else 0.0) - (1.0 if pad.up else 0.0);
    self.fish.step(dx, dy, dt);
    self.invulnerable = max(0.0, self.invulnerable - dt);
    self.banner = max(0.0, self.banner - dt);
    self.spawn_timer -= dt;
    if self.spawn_timer <= 0.0 {
        self.spawn_timer = SPAWN_EVERY;
        self.food.append(
            Food(
                x=self.rng.between(FOOD_RADIUS, WIDTH - FOOD_RADIUS),
                y=-FOOD_RADIUS,
                speed=tide_for(self.level).food_speed,
            ),
        );
    }
    kept: list[Food] = [];
    for piece in self.food {
        piece.fall(dt);
        if self.fish.reaches(piece.x, piece.y, piece.radius) {
            self.fish.size += GROWTH_PER_FOOD;
            self.score += POINTS_PER_FOOD;
        } elif piece.y - piece.radius <= HEIGHT {
            kept.append(piece);
        }
    }
    self.food = kept;
    for jelly in self.jellies {
        jelly.move(dt);
    }
    if self.invulnerable <= 0.0 and self.touching_jelly() {
        self.lives -= 1;
        self.invulnerable = HURT_PAUSE;
        if self.lives <= 0 {
            self.finish("over");
            return;
        }
    }
    if self.fish.size >= tide_for(self.level).goal {
        self.tide_comes();
    }
}

impl Game.reset {
    self.fish = Fish();
    self.food = [];
    self.score = 0;
    self.level = 1;
    self.lives = LIVES_AT_START;
    self.invulnerable = 0.0;
    self.banner = BANNER_TIME;
    self.spawn_timer = 0.0;
    self.jellies = self.spawn_jellies();
    self.phase = "playing";
}

impl Game.finish(ended: str) {
    self.ended_as = ended;
    self.name = "";
    if self.board.qualifies(self.score) {
        self.phase = "entering";
    } else {
        self.phase = ended;
    }
}

impl Game.type_name(pad: Pad) {
    if pad.backspace and len(self.name) > 0 {
        self.name = self.name[0:len(self.name) - 1];
    }
    for ch in pad.typed {
        letter = ch.upper();
        if len(self.name) < NAME_LETTERS and "A" <= letter <= "Z" {
            self.name = self.name + letter;
        }
    }
    if pad.start and len(self.name) == NAME_LETTERS {
        self.board.add(self.name, self.score, self.today);
        self.phase = self.ended_as;
    }
}

impl Game.touching_jelly -> bool {
    for jelly in self.jellies {
        if self.fish.reaches(jelly.x, jelly.y, jelly.radius) {
            return True;
        }
    }
    return False;
}

impl Game.tide_comes {
    if self.level >= LAST_LEVEL {
        self.finish("won");
        return;
    }
    self.level += 1;
    self.fish.size = START_SIZE;
    self.food = [];
    self.jellies = self.spawn_jellies();
    self.banner = BANNER_TIME;
}

impl Game.spawn_jellies -> list[Jelly] {
    tide = tide_for(self.level);
    made: list[Jelly] = [];
    for i in range(tide.jelly_count) {
        heading = 1.0 if i % 2 == 0 else -1.0;
        height = self.rng.between(HEIGHT * 0.3, HEIGHT * 0.9);
        made.append(
            Jelly(
                x=self.rng.between(0.0, WIDTH),
                y=height,
                base_y=height,
                phase=self.rng.between(0.0, 6.28),
                speed=heading * tide.jelly_speed,
            ),
        );
    }
    return made;
}

impl Game.fish_visible -> bool {
    return self.invulnerable <= 0.0 or int(self.invulnerable * 8.0) % 2 == 0;
}
