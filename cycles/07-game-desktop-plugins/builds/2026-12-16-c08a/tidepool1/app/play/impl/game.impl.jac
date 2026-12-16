impl Game.postinit {
    self.start_level(self.level);
}

impl Game.advance(pad: Pad, dt: float) {
    left = min(dt, 0.1);
    while left > 0.0 and self.phase == Phase.PLAYING {
        part = min(left, STEP);
        self.tick(pad, part);
        left -= part;
    }
}

impl Game.tick(pad: Pad, dt: float) {
    self.clock += dt;
    self.safe = max(0.0, self.safe - dt);
    self.tide = max(0.0, self.tide - dt);
    self.fish.steer(pad, dt);
    self.food_timer -= dt;
    if self.food_timer <= 0.0 {
        self.drop_food();
        self.food_timer += self.rules().food_every;
    }
    for food in self.foods {
        food.fall(dt);
    }
    self.foods = [food for food in self.foods if not food.gone()];
    for (slot, jelly) in enumerate(self.jellies) {
        jelly.swim(dt);
        if jelly.off_screen() {
            self.jellies[slot] = self.new_jelly(0);
        }
    }
    self.eat();
    self.sting();
}

impl Game.rules -> Level {
    return LEVELS[min(self.level, len(LEVELS)) - 1];
}

impl Game.start_level(number: int) {
    self.level = number;
    self.fish.size = START_SIZE;
    self.foods = [];
    self.jellies = [self.new_jelly(slot) for slot in range(self.rules().jellies)];
    self.food_timer = 0.5;
    if number > 1 {
        self.tide = TIDE_TIME;
        self.safe = SAFE_TIME;
    }
}

impl Game.new_jelly(slot: int) -> Jelly {
    rules = self.rules();
    rightward = self.rng.random() < 0.5;
    offset = 60.0 + float(slot) * 170.0 + self.rng.uniform(0.0, 80.0);
    start_x = -offset if rightward else POOL_W + offset;
    speed = rules.jelly_speed * self.rng.uniform(0.8, 1.2);
    return Jelly(
        x=start_x,
        base_y=self.rng.uniform(TOP + 80.0, POOL_H - 100.0),
        vx=speed if rightward else -speed,
        amplitude=self.rng.uniform(25.0, 60.0),
        wave=self.rng.uniform(1.0, 2.2),
        phase=self.rng.uniform(0.0, 6.28),
    );
}

impl Game.drop_food {
    rules = self.rules();
    big = self.rng.random() < 0.2;
    radius = 8.0 if big else 5.0;
    self.foods.append(
        Food(
            x=self.rng.uniform(30.0, POOL_W - 30.0),
            y=TOP - radius,
            speed=rules.food_speed * self.rng.uniform(0.8, 1.2),
            radius=radius,
            growth=2.0 if big else 1.0,
            points=25 if big else 10,
            phase=self.rng.uniform(0.0, 6.28),
        ),
    );
}

impl Game.eat {
    kept: list[Food] = [];
    for food in self.foods {
        if self.fish.touches(food.drawn_x(), food.y, food.radius) {
            self.fish.size += food.growth;
            self.score += food.points * self.level;
        } else {
            kept.append(food);
        }
    }
    self.foods = kept;
    if self.fish.size >= self.rules().goal {
        self.score += 100 * self.level;
        if self.level >= len(LEVELS) {
            self.phase = Phase.WON;
        } else {
            self.start_level(self.level + 1);
        }
    }
}

impl Game.sting {
    if self.safe > 0.0 {
        return;
    }
    for jelly in self.jellies {
        if self.fish.touches(jelly.x, jelly.y(), jelly.radius * 0.75) {
            self.lives -= 1;
            self.safe = SAFE_TIME;
            if self.lives <= 0 {
                self.phase = Phase.OVER;
            }
            return;
        }
    }
}

impl Game.blinking -> bool {
    return self.safe > 0.0 and int(self.safe * 10.0) % 2 == 1;
}
