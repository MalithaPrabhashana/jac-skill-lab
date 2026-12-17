impl Fish.step(dx: float, dy: float, dt: float) {
    if dx != 0.0 or dy != 0.0 {
        self.vx += dx * ACCEL * dt;
        self.vy += dy * ACCEL * dt;
    } else {
        slow = max(0.0, 1.0 - FRICTION * dt);
        self.vx = self.vx * slow;
        self.vy = self.vy * slow;
    }
    speed = sqrt(self.vx * self.vx + self.vy * self.vy);
    if speed > TOP_SPEED {
        self.vx = self.vx * TOP_SPEED / speed;
        self.vy = self.vy * TOP_SPEED / speed;
    }
    self.x = self.x + self.vx * dt;
    self.y = self.y + self.vy * dt;
    clamped_x = keep(self.x, self.size, WIDTH - self.size);
    if clamped_x != self.x {
        self.vx = 0.0;
    }
    self.x = clamped_x;
    clamped_y = keep(self.y, self.size, HEIGHT - self.size);
    if clamped_y != self.y {
        self.vy = 0.0;
    }
    self.y = clamped_y;
}

impl Fish.reaches(x: float, y: float, radius: float) -> bool {
    dx = self.x - x;
    dy = self.y - y;
    reach = self.size + radius;
    return dx * dx + dy * dy <= reach * reach;
}
