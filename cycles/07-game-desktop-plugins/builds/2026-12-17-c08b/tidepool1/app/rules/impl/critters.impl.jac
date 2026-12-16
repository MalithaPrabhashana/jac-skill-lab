impl Chance.next -> float {
    self.seed = (self.seed * 1103515245 + 12345) % 2147483648;
    return self.seed / 2147483648.0;
}

impl Chance.between(lo: float, hi: float) -> float {
    return lo + (hi - lo) * self.next();
}

impl Food.drift(dt: float, clock: float) {
    self.y += self.fall * dt;
    self.x += sin(clock * 2.0 + self.sway) * 14.0 * dt;
}

impl Jelly.drift(dt: float, clock: float) {
    self.x += self.vx * dt;
    self.y = self.base_y + sin(clock * self.beat + self.phase) * self.swing;
}

impl Jelly.gone -> bool {
    return (self.vx > 0.0 and self.x > POOL_W + 40.0) or (self.vx < 0.0 and self.x < -40.0);
}
