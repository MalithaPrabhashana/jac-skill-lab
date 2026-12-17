impl Fish.steer(pad: Pad, dt: float) {
    dx = 0.0;
    dy = 0.0;
    if pad.right {
        dx += 1.0;
    }
    if pad.left {
        dx -= 1.0;
    }
    if pad.down {
        dy += 1.0;
    }
    if pad.up {
        dy -= 1.0;
    }
    scale = DIAGONAL if dx != 0.0 and dy != 0.0 else 1.0;
    self.vx = ramp(self.vx, dx * MAX_SPEED * scale, dt);
    self.vy = ramp(self.vy, dy * MAX_SPEED * scale, dt);
    self.x += self.vx * dt;
    self.y += self.vy * dt;
    if dx != 0.0 {
        self.facing = dx;
    }
    self.keep_inside();
}

impl Fish.keep_inside {
    lo_x = self.size;
    hi_x = POOL_W - self.size;
    lo_y = self.size;
    hi_y = POOL_H - self.size;
    if self.x < lo_x {
        self.x = lo_x;
        self.vx = 0.0;
    }
    if self.x > hi_x {
        self.x = hi_x;
        self.vx = 0.0;
    }
    if self.y < lo_y {
        self.y = lo_y;
        self.vy = 0.0;
    }
    if self.y > hi_y {
        self.y = hi_y;
        self.vy = 0.0;
    }
}

impl Fish.reaches(x: float, y: float, radius: float) -> bool {
    dx = x - self.x;
    dy = y - self.y;
    reach = self.size + radius;
    return dx * dx + dy * dy < reach * reach;
}

impl Fish.grow(amount: float) {
    self.size += amount;
}

impl ramp(v: float, target: float, dt: float) -> float {
    rate = ACCEL if abs(target) >= abs(v) else DECEL;
    step = rate * dt;
    if v < target {
        return min(v + step, target);
    }
    return max(v - step, target);
}
