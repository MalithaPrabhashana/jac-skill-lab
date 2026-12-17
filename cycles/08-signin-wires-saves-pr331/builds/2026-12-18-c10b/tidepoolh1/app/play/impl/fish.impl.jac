impl Fish.swim(left: bool, right: bool, up: bool, down: bool, dt: float) {
    dx: float = 0.0;
    dy: float = 0.0;
    if left {
        dx -= 1.0;
    }
    if right {
        dx += 1.0;
    }
    if up {
        dy -= 1.0;
    }
    if down {
        dy += 1.0;
    }
    if dx != 0.0 or dy != 0.0 {
        n = sqrt(dx * dx + dy * dy);
        self.hx = dx / n;
        self.hy = dy / n;
        self.speed = min(320.0, max(150.0, self.speed + 150.0 * dt));
    } else {
        self.speed = max(0.0, self.speed - 300.0 * dt);
    }
    self.x += self.hx * self.speed * dt;
    self.y += self.hy * self.speed * dt;
    r = self.radius();
    self.x = min(POOL_W - r, max(r, self.x));
    self.y = min(POOL_H - r, max(r, self.y));
}

impl Fish.radius -> float {
    return 16.0 * self.size;
}
