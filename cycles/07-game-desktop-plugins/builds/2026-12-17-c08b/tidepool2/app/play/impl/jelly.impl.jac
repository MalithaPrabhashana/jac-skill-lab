impl Jelly.drift(dt: float) {
    self.age += dt;
    self.x += self.heading * self.speed * dt;
}

impl Jelly.y -> float {
    return self.base_y + sin(self.age * self.freq + self.phase) * self.amp;
}

impl Jelly.is_past -> bool {
    return (self.heading > 0.0 and self.x > POOL_W + OFFSTAGE)
        or (self.heading < 0.0 and self.x < -OFFSTAGE);
}

impl Jelly.touches(fish: Fish) -> bool {
    dx = self.x - fish.x;
    dy = self.y() + self.radius * 0.4 - fish.y;
    reach = self.radius * 0.9 + fish.radius * 0.8;
    return dx * dx + dy * dy < reach * reach;
}
