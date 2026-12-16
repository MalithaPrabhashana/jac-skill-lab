impl Fish.steer(pad: Pad, dt: float) {
    ax = 0.0;
    ay = 0.0;
    if pad.left {
        ax -= 1.0;
    }
    if pad.right {
        ax += 1.0;
    }
    if pad.up {
        ay -= 1.0;
    }
    if pad.down {
        ay += 1.0;
    }
    if ax != 0.0 and ay != 0.0 {
        ax *= 0.7071;
        ay *= 0.7071;
    }
    self.vx += ax * ACCEL * dt;
    self.vy += ay * ACCEL * dt;
    if ax == 0.0 {
        self.vx -= self.vx * min(1.0, DRAG * dt);
    }
    if ay == 0.0 {
        self.vy -= self.vy * min(1.0, DRAG * dt);
    }
    top_speed = self.speed();
    if top_speed > MAX_SPEED {
        self.vx *= MAX_SPEED / top_speed;
        self.vy *= MAX_SPEED / top_speed;
    }
    self.x += self.vx * dt;
    self.y += self.vy * dt;
    half = self.size;
    if self.x < half {
        self.x = half;
        self.vx = 0.0;
    }
    if self.x > POOL_W - half {
        self.x = POOL_W - half;
        self.vx = 0.0;
    }
    if self.y < TOP + half * 0.6 {
        self.y = TOP + half * 0.6;
        self.vy = 0.0;
    }
    if self.y > POOL_H - half * 0.6 {
        self.y = POOL_H - half * 0.6;
        self.vy = 0.0;
    }
    if self.vx > 5.0 {
        self.facing = 1.0;
    } elif self.vx < -5.0 {
        self.facing = -1.0;
    }
}

impl Fish.speed -> float {
    return (self.vx * self.vx + self.vy * self.vy) ** 0.5;
}

impl Fish.touches(px: float, py: float, radius: float) -> bool {
    dx = px - self.x;
    dy = py - self.y;
    reach = self.size + radius;
    return dx * dx + dy * dy <= reach * reach;
}
