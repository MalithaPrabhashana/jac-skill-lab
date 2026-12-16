impl Food.postinit {
    self.home = self.x;
}

impl Food.drift(dt: float) {
    self.age += dt;
    self.y += self.speed * dt;
    self.x = self.home + sin(self.age * 2.2 + self.phase) * 10.0;
}

impl Food.touches(fish: Fish) -> bool {
    return hypot(fish.x - self.x, fish.y - self.y) < fish.radius + self.radius;
}

impl Jelly.postinit {
    self.y = self.line + sin(self.phase) * self.swing;
}

impl Jelly.drift(dt: float) {
    self.age += dt;
    self.x += self.heading * self.speed * dt;
    self.y = self.line + sin(self.age * self.pace + self.phase) * self.swing;
}

impl Jelly.touches(fish: Fish) -> bool {
    return hypot(fish.x - self.x, fish.y - (self.y + 6.0)) < fish.radius * 0.8 + self.radius;
}

impl Jelly.gone(width: float) -> bool {
    return (self.heading > 0.0 and self.x > width + 60.0)
        or (self.heading < 0.0 and self.x < -60.0);
}
