impl Jelly.move(dt: float) {
    self.clock += dt;
    self.x += self.speed * dt;
    if self.speed > 0.0 and self.x > WIDTH + self.radius {
        self.x = -self.radius;
    } elif self.speed < 0.0 and self.x < -self.radius {
        self.x = WIDTH + self.radius;
    }
    self.y = self.base_y + WAVE_HEIGHT * sin(self.clock * WAVE_RATE + self.phase);
}
