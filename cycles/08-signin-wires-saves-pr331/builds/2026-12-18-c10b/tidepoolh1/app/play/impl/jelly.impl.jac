impl Jelly.y -> float {
    return self.base + 40.0 * sin(self.phase);
}

impl Jelly.step(dt: float) {
    self.x += self.speed * dt;
    self.phase += 2.0 * dt;
    if self.x < -2.0 * JELLY_R {
        self.x = POOL_W + 2.0 * JELLY_R;
    } elif self.x > POOL_W + 2.0 * JELLY_R {
        self.x = -2.0 * JELLY_R;
    }
}

impl make_jellies(count: int, speed: float) -> list[Jelly] {
    jellies: list[Jelly] = [];
    for i in range(count) {
        going = speed;
        if uniform(0.0, 1.0) < 0.5 {
            going = -speed;
        }
        jellies.append(
            Jelly(
                x=uniform(0.0, POOL_W),
                base=uniform(140.0, 520.0),
                speed=going,
                phase=uniform(0.0, 6.28),
            ),
        );
    }
    return jellies;
}
