impl eased(v: float, want: float, dt: float) -> float {
    if want == 0.0 {
        drop = 520.0 * dt;
        if abs(v) <= drop {
            return 0.0;
        }
        return v - drop if v > 0.0 else v + drop;
    }
    return v + want * 760.0 * dt;
}

impl Fish.top_speed -> float {
    return max(170.0, 290.0 - (self.size - 14.0) * 2.0);
}

impl Fish.steer(pad: Pad, dt: float) {
    wx = (1.0 if pad.right else 0.0) - (1.0 if pad.left else 0.0);
    wy = (1.0 if pad.down else 0.0) - (1.0 if pad.up else 0.0);
    self.vx = eased(self.vx, wx, dt);
    self.vy = eased(self.vy, wy, dt);
    cap = self.top_speed();
    speed = (self.vx * self.vx + self.vy * self.vy) ** 0.5;
    if speed > cap {
        self.vx = self.vx * cap / speed;
        self.vy = self.vy * cap / speed;
    }
    self.x += self.vx * dt;
    self.y += self.vy * dt;
    r = self.size;
    half = r * 1.8;
    if self.x < half {
        self.x = half;
        self.vx = 0.0;
    }
    if self.x > POOL_W - half {
        self.x = POOL_W - half;
        self.vx = 0.0;
    }
    if self.y < SURFACE + r {
        self.y = SURFACE + r;
        self.vy = 0.0;
    }
    if self.y > FLOOR - r {
        self.y = FLOOR - r;
        self.vy = 0.0;
    }
    if wx != 0.0 {
        self.facing = wx;
    }
}
