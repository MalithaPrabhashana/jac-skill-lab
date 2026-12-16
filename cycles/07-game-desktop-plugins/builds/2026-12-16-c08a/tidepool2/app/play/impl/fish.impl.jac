impl swim_axis(v: float, dir: float, dt: float) -> float {
    if dir == 0.0 {
        slowed = v * exp(-DRAG * dt);
        if abs(slowed) < 2.0 {
            return 0.0;
        }
        return slowed;
    }
    along = v * dir;
    if along < BASE_SPEED {
        along = BASE_SPEED;
    }
    along = min(along + ACCEL * dt, MAX_SPEED);
    return along * dir;
}

impl Fish.steer(dx: float, dy: float, dt: float) {
    self.vx = swim_axis(self.vx, dx, dt);
    self.vy = swim_axis(self.vy, dy, dt);
    if dx != 0.0 {
        self.facing = dx;
    }
    self.guard = max(0.0, self.guard - dt);
    self.x += self.vx * dt;
    self.y += self.vy * dt;
}

impl Fish.keep_inside(left: float, top: float, right: float, bottom: float) {
    if self.x < left + self.radius {
        self.x = left + self.radius;
        self.vx = 0.0;
    }
    if self.x > right - self.radius {
        self.x = right - self.radius;
        self.vx = 0.0;
    }
    if self.y < top + self.radius {
        self.y = top + self.radius;
        self.vy = 0.0;
    }
    if self.y > bottom - self.radius {
        self.y = bottom - self.radius;
        self.vy = 0.0;
    }
}

impl Fish.grow(amount: float) {
    self.radius += amount;
}

impl Fish.can_be_hurt -> bool {
    return self.guard <= 0.0;
}

impl Fish.shown -> bool {
    return self.guard <= 0.0 or int(self.guard * 10.0) % 2 == 0;
}
