impl Food.drift(dt: float) {
    self.age += dt;
    self.y += self.speed * dt;
}

impl Food.shown_x -> float {
    return self.x + sin(self.age * 2.0 + self.sway) * 10.0;
}

impl Food.is_gone -> bool {
    return self.y - self.radius > POOL_H;
}

impl Food.touches(fish: Fish) -> bool {
    dx = self.shown_x() - fish.x;
    dy = self.y - fish.y;
    reach = fish.radius + self.radius;
    return dx * dx + dy * dy < reach * reach;
}
