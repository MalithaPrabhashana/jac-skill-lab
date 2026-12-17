impl Food.fall(speed: float, dt: float) {
    self.y += speed * dt;
}

impl Game.postinit {
    self.start_tide();
}

impl Game.advance(pad: Pad, dt: float) {
    if self.status != "playing" {
        return;
    }
    self.fish.steer(pad, dt);
    self.spawn_timer += dt;
    if self.spawn_timer >= SPAWN_EVERY {
        self.spawn_timer -= SPAWN_EVERY;
        self.drop_food();
    }
    speed = food_speed(self.level);
    for food in self.foods {
        food.fall(speed, dt);
    }
    self.eat_food();
    self.foods = [food for food in self.foods if food.alive and food.y < POOL_H + FOOD_RADIUS];
    for jelly in self.jellies {
        jelly.advance(dt, self.rng);
    }
    self.hurt_timer = max(0.0, self.hurt_timer - dt);
    self.tide_timer = max(0.0, self.tide_timer - dt);
    self.touch_jellies();
    self.check_tide();
}

impl Game.drop_food {
    x = self.rng.span(FOOD_RADIUS, POOL_W - FOOD_RADIUS);
    self.foods.append(Food(x=x, y=-FOOD_RADIUS));
}

impl Game.eat_food {
    for food in self.foods {
        if food.alive and self.fish.reaches(food.x, food.y, FOOD_RADIUS) {
            food.alive = False;
            self.fish.grow(GROWTH_PER_FOOD);
            self.score += POINTS_PER_FOOD;
            self.eaten += 1;
        }
    }
}

impl Game.touch_jellies {
    if self.hurt_timer > 0.0 {
        return;
    }
    for jelly in self.jellies {
        if self.fish.reaches(jelly.x, jelly.y, jelly.radius) {
            self.lives -= 1;
            self.hurt_timer = HURT_SECONDS;
            if self.lives <= 0 {
                self.lives = 0;
                self.status = "over";
            }
            return;
        }
    }
}

impl Game.check_tide {
    if self.fish.size < goal_size(self.level) {
        return;
    }
    if self.level >= TIDE_COUNT {
        self.status = "won";
        return;
    }
    self.level += 1;
    self.start_tide();
}

impl Game.start_tide {
    self.foods = [];
    self.jellies = [];
    for i = 0 while i < jelly_count(self.level) with i += 1 {
        self.jellies.append(spawn_jelly(self.rng, jelly_speed(self.level)));
    }
    if self.level > 1 {
        self.tide_timer = TIDE_SECONDS;
    }
}

impl Game.fish_visible -> bool {
    return self.hurt_timer <= 0.0 or int(self.hurt_timer * 10.0) % 2 == 0;
}
