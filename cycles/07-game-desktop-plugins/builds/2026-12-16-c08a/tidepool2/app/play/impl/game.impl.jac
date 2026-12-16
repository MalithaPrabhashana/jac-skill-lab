impl Game.postinit {
    self.rng = Random(self.seed);
    self.new_game();
    self.mode = Mode.TITLE;
}

impl Game.new_game {
    self.score = 0;
    self.lives = START_LIVES;
    self.won = False;
    self.name = "";
    self.new_rank = -1;
    self.start_level(1);
}

impl Game.start_level(n: int) {
    self.level = n;
    self.mode = Mode.PLAYING;
    self.fish = Fish(x=WIDTH / 2.0, y=(SURFACE + FLOOR) / 2.0, radius=START_RADIUS);
    self.foods = [];
    self.jellies = [];
    self.eaten = 0;
    self.food_timer = 0.3;
    self.jelly_timer = 2.0;
}

impl Game.advance(pad: Pad, dt: float) {
    self.press(pad);
    self.lag += min(dt, 0.25);
    while self.lag >= STEP {
        self.step(pad, STEP);
        self.lag -= STEP;
    }
}

impl Game.press(pad: Pad) {
    if self.mode == Mode.TITLE {
        if pad.start {
            self.new_game();
        }
    } elif self.mode == Mode.PLAYING or self.mode == Mode.TIDE {
        if pad.pause {
            self.paused_from = self.mode;
            self.mode = Mode.PAUSED;
        }
    } elif self.mode == Mode.PAUSED {
        if pad.pause {
            self.mode = self.paused_from;
        }
    } elif self.mode == Mode.NAMING {
        self.type_name(pad);
    } elif pad.start and self.end_time >= END_PAUSE {
        self.new_game();
    }
}

impl Game.type_name(pad: Pad) {
    if pad.erase and len(self.name) > 0 {
        self.name = self.name[:-1];
    }
    for ch in pad.letters.upper() {
        if "A" <= ch <= "Z" and len(self.name) < NAME_LENGTH {
            self.name += ch;
        }
    }
    if pad.start and len(self.name) == NAME_LENGTH {
        self.new_rank = self.scores.add(Entry(name=self.name, score=self.score, day=self.today));
        self.scores_dirty = True;
        self.mode = Mode.WON if self.won else Mode.OVER;
        self.end_time = 0.0;
    }
}

impl Game.finish(won: bool) {
    self.won = won;
    self.end_time = 0.0;
    self.foods = [];
    if self.scores.qualifies(self.score) {
        self.name = "";
        self.mode = Mode.NAMING;
    } else {
        self.mode = Mode.WON if won else Mode.OVER;
    }
}

impl Game.step(pad: Pad, dt: float) {
    if self.mode == Mode.PAUSED {
        return;
    }
    self.clock += dt;
    self.end_time += dt;
    if self.mode == Mode.PLAYING {
        self.swim(pad, dt);
        self.feed(dt);
        self.sting(dt);
        self.check_growth();
    } elif self.mode == Mode.TIDE {
        self.swim(pad, dt);
        self.tide(dt);
    } else {
        for jelly in self.jellies {
            jelly.drift(dt);
        }
    }
}

impl Game.swim(pad: Pad, dt: float) {
    dx = float(int(pad.right) - int(pad.left));
    dy = float(int(pad.down) - int(pad.up));
    self.fish.steer(dx, dy, dt);
    self.fish.keep_inside(0.0, SURFACE, WIDTH, FLOOR);
}

impl Game.drop_food {
    spec = level_spec(self.level);
    x = self.rng.uniform(30.0, WIDTH - 30.0);
    speed = spec.food_speed * self.rng.uniform(0.8, 1.2);
    self.foods.append(Food(x=x, y=SURFACE - 8.0, speed=speed, phase=self.rng.uniform(0.0, 6.28)));
}

impl Game.feed(dt: float) {
    self.food_timer -= dt;
    if self.food_timer <= 0.0 {
        self.drop_food();
        self.food_timer += level_spec(self.level).food_every;
    }
    kept: list[Food] = [];
    for food in self.foods {
        food.drift(dt);
        if food.touches(self.fish) {
            self.eaten += 1;
            self.score += FOOD_POINTS * self.level;
            self.fish.grow(GROW);
        } elif food.y - food.radius < FLOOR {
            kept.append(food);
        }
    }
    self.foods = kept;
}

impl Game.send_jelly {
    spec = level_spec(self.level);
    heading = 1.0 if self.rng.random() < 0.5 else -1.0;
    x = -40.0 if heading > 0.0 else WIDTH + 40.0;
    swing = self.rng.uniform(30.0, 80.0);
    line = self.rng.uniform(SURFACE + swing + 30.0, FLOOR - swing - 40.0);
    self.jellies.append(
        Jelly(
            x=x,
            line=line,
            heading=heading,
            speed=spec.jelly_speed * self.rng.uniform(0.85, 1.15),
            swing=swing,
            pace=self.rng.uniform(1.2, 2.4),
            phase=self.rng.uniform(0.0, 6.28),
        ),
    );
}

impl Game.sting(dt: float) {
    self.jelly_timer -= dt;
    if self.jelly_timer <= 0.0 {
        if len(self.jellies) < level_spec(self.level).jellies {
            self.send_jelly();
        }
        self.jelly_timer = JELLY_GAP;
    }
    kept: list[Jelly] = [];
    for jelly in self.jellies {
        jelly.drift(dt);
        if jelly.touches(self.fish) and self.fish.can_be_hurt() {
            self.lives -= 1;
            self.fish.guard = GUARD_TIME;
            if self.lives <= 0 {
                self.finish(False);
            }
        }
        if not jelly.gone(WIDTH) {
            kept.append(jelly);
        }
    }
    self.jellies = kept;
}

impl Game.check_growth {
    if self.mode != Mode.PLAYING or self.fish.radius < GOAL_RADIUS {
        return;
    }
    self.score += LEVEL_BONUS * self.level;
    if self.level >= LAST_LEVEL {
        self.finish(True);
    } else {
        self.mode = Mode.TIDE;
        self.tide_left = TIDE_TIME;
        self.foods = [];
    }
}

impl Game.tide(dt: float) {
    for jelly in self.jellies {
        jelly.drift(dt);
    }
    self.tide_left -= dt;
    if self.tide_left <= 0.0 {
        self.start_level(self.level + 1);
    }
}
