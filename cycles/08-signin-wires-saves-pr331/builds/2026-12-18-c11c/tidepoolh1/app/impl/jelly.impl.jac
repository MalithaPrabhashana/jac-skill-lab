impl Jelly.advance(dt: float, rng: Rng) {
    self.x += self.speed * dt;
    self.clock += dt;
    self.y = self.lane + WAVE_HEIGHT * sin(self.clock * WAVE_RATE + self.phase);
    if self.speed > 0.0 and self.x > POOL_W + 2.0 * self.radius {
        self.x = -2.0 * self.radius;
        self.lane = rng.span(LANE_TOP, LANE_BOTTOM);
    }
    if self.speed < 0.0 and self.x < -2.0 * self.radius {
        self.x = POOL_W + 2.0 * self.radius;
        self.lane = rng.span(LANE_TOP, LANE_BOTTOM);
    }
}

impl spawn_jelly(rng: Rng, speed: float) -> Jelly {
    lane = rng.span(LANE_TOP, LANE_BOTTOM);
    going_right = rng.unit() < 0.5;
    if going_right {
        x = -2.0 * JELLY_RADIUS - rng.span(0.0, POOL_W / 2.0);
    } else {
        x = POOL_W + 2.0 * JELLY_RADIUS + rng.span(0.0, POOL_W / 2.0);
    }
    return Jelly(
        x=x, lane=lane, phase=rng.span(0.0, 6.28), speed=speed if going_right else -speed, y=lane
    );
}
