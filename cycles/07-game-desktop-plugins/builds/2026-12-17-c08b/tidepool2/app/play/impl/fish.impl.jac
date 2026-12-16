impl axis_speed(v: float, push: float, dt: float) -> float {
    if push == 0.0 {
        if v > 0.0 {
            return max(0.0, v - DRAG * dt);
        }
        return min(0.0, v + DRAG * dt);
    }
    if v * push < BASE_SPEED {
        return push * BASE_SPEED;
    }
    return push * min(MAX_SPEED, abs(v) + ACCEL * dt);
}

impl Fish.steer(pad: Pad, dt: float) {
    push_x = (1.0 if pad.right else 0.0) - (1.0 if pad.left else 0.0);
    push_y = (1.0 if pad.down else 0.0) - (1.0 if pad.up else 0.0);
    self.vx = axis_speed(self.vx, push_x, dt);
    self.vy = axis_speed(self.vy, push_y, dt);
    speed = (self.vx * self.vx + self.vy * self.vy) ** 0.5;
    if speed > MAX_SPEED {
        self.vx = self.vx * MAX_SPEED / speed;
        self.vy = self.vy * MAX_SPEED / speed;
    }
    self.x += self.vx * dt;
    self.y += self.vy * dt;
    if self.x < self.radius {
        self.x = self.radius;
        self.vx = 0.0;
    } elif self.x > POOL_W - self.radius {
        self.x = POOL_W - self.radius;
        self.vx = 0.0;
    }
    if self.y < SURFACE + self.radius {
        self.y = SURFACE + self.radius;
        self.vy = 0.0;
    } elif self.y > POOL_H - self.radius {
        self.y = POOL_H - self.radius;
        self.vy = 0.0;
    }
    if push_x != 0.0 {
        self.facing = push_x;
    }
    self.guard = max(0.0, self.guard - dt);
}

impl Fish.hurt {
    self.guard = GUARD_TIME;
}

impl Fish.is_guarded -> bool {
    return self.guard > 0.0;
}

impl Fish.is_shown -> bool {
    return self.guard <= 0.0 or int(self.guard * 10.0) % 2 == 0;
}
