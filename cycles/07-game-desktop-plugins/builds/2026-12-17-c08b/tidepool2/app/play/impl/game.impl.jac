impl Game.postinit {
    self.start_level();
}

impl Game.level -> Level {
    return level_of(self.level_no);
}

impl Game.water -> Tint {
    now = self.level().water;
    if self.phase == Phase.TIDE {
        return now.blend(level_of(self.level_no + 1).water, 1.0 - self.tide_left / TIDE_TIME);
    }
    return now;
}

impl Game.start_level {
    self.fish = Fish();
    self.foods = [];
    self.food_wait = 0.4;
    self.jellies = [self.new_jelly(i) for i in range(self.level().jellies)];
}

impl Game.reset {
    self.level_no = 1;
    self.lives = START_LIVES;
    self.score = 0;
    self.eaten = 0;
    self.naming = False;
    self.name = "";
    self.rank = -1;
    self.phase = Phase.PLAYING;
    self.start_level();
}

impl Game.is_over -> bool {
    return self.phase == Phase.OVER or self.phase == Phase.WON;
}

impl Game.respond(pad: Pad) {
    if self.phase == Phase.TITLE {
        if pad.start {
            self.reset();
        }
    } elif self.phase == Phase.PLAYING {
        if pad.pause {
            self.phase = Phase.PAUSED;
        }
    } elif self.phase == Phase.PAUSED {
        if pad.pause {
            self.phase = Phase.PLAYING;
        }
    } elif self.is_over() {
        if self.naming {
            self.type_name(pad);
        } elif pad.start {
            self.phase = Phase.TITLE;
            self.start_level();
        }
    }
}

impl Game.type_name(pad: Pad) {
    if pad.erase and self.name {
        self.name = self.name[:-1];
    }
    self.name = clean_name(self.name + pad.typed);
    if pad.start and len(self.name) == NAME_LEN {
        self.rank = self.scores.add(ScoreEntry(name=self.name, score=self.score, day=today()));
        self.scores.save();
        self.naming = False;
    }
}

impl Game.finish(ending: Phase) {
    self.phase = ending;
    self.naming = self.scores.qualifies(self.score);
    self.name = "";
    self.rank = -1;
}

impl Game.advance(pad: Pad, dt: float) {
    self.respond(pad);
    left = min(dt, 0.1);
    while left > 0.0 {
        part = min(left, STEP);
        self.tick(pad, part);
        left -= part;
    }
}

impl Game.tick(pad: Pad, dt: float) {
    self.clock += dt;
    if self.phase == Phase.TIDE {
        self.fish.steer(pad, dt);
        self.tide_left -= dt;
        if self.tide_left <= 0.0 {
            self.level_no += 1;
            self.phase = Phase.PLAYING;
            self.start_level();
        }
        return;
    }
    if self.phase != Phase.PLAYING {
        return;
    }
    self.fish.steer(pad, dt);
    self.food_wait -= dt;
    if self.food_wait <= 0.0 {
        self.drop_food();
        self.food_wait += self.level().food_every;
    }
    for food in self.foods {
        food.drift(dt);
    }
    for (i, jelly) in enumerate(self.jellies) {
        jelly.drift(dt);
        if jelly.is_past() {
            self.jellies[i] = self.new_jelly(0);
        }
    }
    self.feed();
    self.sting();
    self.check_growth();
}

impl Game.drop_food {
    self.foods.append(
        Food(
            x=self.rng.uniform(30.0, POOL_W - 30.0),
            y=SURFACE - FOOD_RADIUS,
            speed=self.level().food_speed * self.rng.uniform(0.8, 1.2),
            sway=self.rng.uniform(0.0, 6.28),
        ),
    );
}

impl Game.new_jelly(order: int) -> Jelly {
    heading = 1.0 if self.rng.random() < 0.5 else -1.0;
    start = -OFFSTAGE + 10.0 if heading > 0.0 else POOL_W + OFFSTAGE - 10.0;
    return Jelly(
        x=start - heading * order * 260.0,
        base_y=self.rng.uniform(SURFACE + 90.0, POOL_H - 110.0),
        heading=heading,
        speed=self.level().jelly_speed * self.rng.uniform(0.85, 1.15),
        amp=self.rng.uniform(25.0, 60.0),
        freq=self.rng.uniform(1.2, 2.2),
        phase=self.rng.uniform(0.0, 6.28),
    );
}

impl Game.feed {
    kept: list[Food] = [];
    for food in self.foods {
        if food.touches(self.fish) {
            self.eaten += 1;
            self.score += FOOD_POINTS * self.level_no;
            self.fish.radius += GROWTH;
        } elif not food.is_gone() {
            kept.append(food);
        }
    }
    self.foods = kept;
}

impl Game.sting {
    if self.fish.is_guarded() {
        return;
    }
    for jelly in self.jellies {
        if jelly.touches(self.fish) {
            self.lives -= 1;
            self.fish.hurt();
            if self.lives <= 0 {
                self.finish(Phase.OVER);
            }
            return;
        }
    }
}

impl Game.check_growth {
    if self.fish.radius < self.level().goal_radius {
        return;
    }
    self.score += LEVEL_BONUS * self.level_no;
    if self.level_no >= len(LEVELS) {
        self.finish(Phase.WON);
        return;
    }
    self.phase = Phase.TIDE;
    self.tide_left = TIDE_TIME;
    self.foods = [];
    self.jellies = [];
}
