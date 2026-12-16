impl Food.fall(dt: float) {
    self.age += dt;
    self.y += self.speed * dt;
}

impl Food.gone -> bool {
    return self.y - self.radius > POOL_H;
}

impl Food.drawn_x -> float {
    return self.x + sin(self.age * 2.5 + self.phase) * 6.0;
}

impl Jelly.swim(dt: float) {
    self.age += dt;
    self.x += self.vx * dt;
}

impl Jelly.y -> float {
    return self.base_y + sin(self.age * self.wave + self.phase) * self.amplitude;
}

impl Jelly.off_screen -> bool {
    return (self.vx > 0.0 and self.x - self.radius > POOL_W + 40.0)
        or (self.vx < 0.0 and self.x + self.radius < -40.0);
}
