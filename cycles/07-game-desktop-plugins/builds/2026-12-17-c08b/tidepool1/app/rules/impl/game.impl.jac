impl Game.tune -> Tune {
    return tune_for(self.level);
}

impl Game.advance(pad: Pad, dt: float) {
    self.shown += dt;
    match self.phase {
        case Phase.TITLE:
            if pad.start {
                self.begin();
            }
        case Phase.PLAYING:
            if pad.pause {
                self.phase = Phase.PAUSED;
            } else {
                self.swim(pad, dt);
            }
        case Phase.PAUSED:
            if pad.pause {
                self.phase = Phase.PLAYING;
            }
        case Phase.NAMING:
            self.type_name(pad);
        case _:
            if pad.start {
                self.phase = Phase.TITLE;
            }
    }
}

impl Game.begin {
    self.fish = Fish();
    self.foods = [];
    self.jellies = [];
    self.score = 0;
    self.eaten = 0;
    self.lives = START_LIVES;
    self.level = 1;
    self.guard = 0.0;
    self.tide = 0.0;
    self.food_wait = 0.5;
    self.won = False;
    self.name = "";
    self.rank = -1;
    self.fill_jellies(False);
    self.phase = Phase.PLAYING;
}

impl Game.finish(won: bool) {
    self.won = won;
    self.rank = -1;
    if self.board.qualifies(self.score) {
        self.name = "";
        self.phase = Phase.NAMING;
    } else {
        self.phase = Phase.WON if won else Phase.OVER;
    }
}

impl Game.type_name(pad: Pad) {
    for letter in pad.letters.upper() {
        if letter.isalpha() and len(self.name) < NAME_LENGTH {
            self.name += letter;
        }
    }
    if pad.erase and self.name {
        self.name = self.name[:-1];
    }
    if pad.start and len(self.name) == NAME_LENGTH {
        day = self.today or today();
        self.rank = self.board.add(Entry(name=self.name, score=self.score, day=day));
        save_board(self.board, self.board_path);
        self.phase = Phase.WON if self.won else Phase.OVER;
    }
}

impl Game.swim(pad: Pad, dt: float) {
    self.clock += dt;
    self.guard = max(0.0, self.guard - dt);
    self.tide = max(0.0, self.tide - dt);
    self.fish.steer(pad, dt);
    self.food_wait -= dt;
    if self.food_wait <= 0.0 {
        self.drop_food();
        self.food_wait += self.tune().food_every;
    }
    for food in self.foods {
        food.drift(dt, self.clock);
    }
    self.foods = [food for food in self.foods if food.y < FLOOR];
    for jelly in self.jellies {
        jelly.drift(dt, self.clock);
    }
    self.jellies = [jelly for jelly in self.jellies if not jelly.gone()];
    self.fill_jellies(False);
    self.eat();
    self.sting();
    if self.phase == Phase.PLAYING {
        self.rise();
    }
}

impl Game.drop_food {
    self.foods.append(
        Food(
            x=self.chance.between(30.0, POOL_W - 30.0),
            y=-10.0,
            fall=self.tune().food_fall * self.chance.between(0.8, 1.25),
            sway=self.chance.between(0.0, 6.28),
        ),
    );
}

impl Game.add_jelly(anywhere: bool) {
    t = self.tune();
    leftward = self.chance.next() < 0.5;
    speed = t.jelly_speed * self.chance.between(0.75, 1.25);
    x = POOL_W + 30.0 if leftward else -30.0;
    if anywhere {
        x = self.chance.between(40.0, POOL_W - 40.0);
        if abs(x - self.fish.x) < 160.0 {
            x = POOL_W - 60.0 if self.fish.x < POOL_W / 2.0 else 60.0;
        }
    }
    jelly = Jelly(
        x=x,
        base_y=self.chance.between(90.0, FLOOR - 90.0),
        vx=-speed if leftward else speed,
        phase=self.chance.between(0.0, 6.28),
        swing=self.chance.between(25.0, 60.0),
        beat=self.chance.between(1.2, 2.2),
    );
    jelly.drift(0.0, self.clock);
    self.jellies.append(jelly);
}

impl Game.fill_jellies(anywhere: bool) {
    while len(self.jellies) < self.tune().jellies {
        self.add_jelly(anywhere);
    }
}

impl Game.eat {
    fish = self.fish;
    kept: list[Food] = [];
    for food in self.foods {
        dx = food.x - fish.x;
        dy = food.y - fish.y;
        reach = fish.size + food.radius;
        if dx * dx + dy * dy <= reach * reach {
            self.eaten += 1;
            self.score += FOOD_POINTS * self.level;
            fish.size += GROW_BY;
        } else {
            kept.append(food);
        }
    }
    self.foods = kept;
}

impl Game.sting {
    if self.guard > 0.0 {
        return;
    }
    fish = self.fish;
    for jelly in self.jellies {
        dx = jelly.x - fish.x;
        dy = jelly.y - fish.y;
        reach = (fish.size + jelly.radius) * 0.8;
        if dx * dx + dy * dy <= reach * reach {
            self.lives -= 1;
            self.guard = GUARD_TIME;
            if self.lives <= 0 {
                self.lives = 0;
                self.finish(False);
            }
            return;
        }
    }
}

impl Game.rise {
    if self.fish.size < self.tune().grow_to {
        return;
    }
    self.score += LEVEL_POINTS * self.level;
    if self.level >= LAST_LEVEL {
        self.finish(True);
        return;
    }
    self.level += 1;
    self.fish.size = START_SIZE;
    self.foods = [];
    self.jellies = [];
    self.fill_jellies(True);
    self.food_wait = 0.5;
    self.tide = 2.5;
    self.guard = GUARD_TIME;
}
