impl Game.load_scores(text: str) {
    self.best = parse_scores(text);
}

impl Game.scores_text -> str {
    return format_scores(self.best);
}

impl Game.begin_run {
    self.fish = Fish();
    self.score = 0;
    self.lives = 3;
    self.hurt = 0.0;
    self.paused = False;
    self.name = "";
    self.phase = "play";
    self.start_level(1);
}

impl Game.start_level(n: int) {
    lvl = level_of(n);
    self.level = n;
    self.fish.size = 1.0;
    self.foods = [];
    self.jellies = make_jellies(lvl.jellies, lvl.jelly_speed);
    self.spawn_in = 0.0;
    self.banner = 2.0;
}

impl Game.advance(pad: Pad, dt: float) {
    if self.phase == "title" {
        if pad.enter_now {
            self.begin_run();
        }
        return;
    }
    if self.phase == "name" {
        self.type_name(pad);
        return;
    }
    if self.phase != "play" {
        if pad.enter_now {
            self.phase = "title";
        }
        return;
    }
    if pad.pause_now {
        self.paused = not self.paused;
    }
    if self.paused {
        return;
    }
    self.fish.swim(pad.left, pad.right, pad.up, pad.down, dt);
    if self.banner > 0.0 {
        self.banner -= dt;
    }
    if self.hurt > 0.0 {
        self.hurt -= dt;
    }
    lvl = level_of(self.level);
    self.spawn_in -= dt;
    if self.spawn_in <= 0.0 {
        self.spawn_food(lvl.food_fall);
        self.spawn_in = lvl.food_every;
    }
    kept: list[Food] = [];
    for food in self.foods {
        food.step(dt);
        if food.y < POOL_H + FOOD_R {
            kept.append(food);
        }
    }
    self.foods = kept;
    for jelly in self.jellies {
        jelly.step(dt);
    }
    self.eat_food();
    self.touch_jellies();
    if self.phase == "play" {
        self.check_growth();
    }
}

impl Game.type_name(pad: Pad) {
    if pad.backspace_now and len(self.name) > 0 {
        self.name = self.name[0:len(self.name) - 1];
    }
    code = pad.letter;
    if code >= 97 and code <= 122 {
        code -= 32;
    }
    if code >= 65 and code <= 90 and len(self.name) < 3 {
        self.name += chr(code);
    }
    if pad.enter_now and len(self.name) == 3 {
        self.best = add_score(self.best, Score(name=self.name, score=self.score, date=self.today));
        self.dirty = True;
        self.phase = self.outcome;
    }
}

impl Game.end_run(outcome: str) {
    self.outcome = outcome;
    self.paused = False;
    if makes_table(self.best, self.score) {
        self.name = "";
        self.phase = "name";
    } else {
        self.phase = outcome;
    }
}

impl Game.spawn_food(fall: float) {
    self.foods.append(Food(x=uniform(FOOD_R, POOL_W - FOOD_R), y=-FOOD_R, fall=fall));
}

impl Game.eat_food {
    kept: list[Food] = [];
    reach = self.fish.radius() + FOOD_R;
    for food in self.foods {
        dx = food.x - self.fish.x;
        dy = food.y - self.fish.y;
        if dx * dx + dy * dy <= reach * reach {
            self.fish.size += 0.2;
            self.score += 10;
        } else {
            kept.append(food);
        }
    }
    self.foods = kept;
}

impl Game.touch_jellies {
    if self.hurt > 0.0 {
        return;
    }
    reach = self.fish.radius() + JELLY_R;
    for jelly in self.jellies {
        dx = jelly.x - self.fish.x;
        dy = jelly.y() - self.fish.y;
        if dx * dx + dy * dy <= reach * reach {
            self.lives -= 1;
            self.hurt = 2.0;
            if self.lives <= 0 {
                self.end_run("over");
            }
            return;
        }
    }
}

impl Game.check_growth {
    if self.fish.size >= level_of(self.level).goal {
        if self.level >= last_level() {
            self.end_run("won");
        } else {
            self.start_level(self.level + 1);
        }
    }
}
