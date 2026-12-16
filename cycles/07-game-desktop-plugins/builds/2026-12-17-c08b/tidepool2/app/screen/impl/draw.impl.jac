impl shade(c: Color, k: float) -> Color {
    return Color(
        r=int(min(255.0, c.r * k)), g=int(min(255.0, c.g * k)), b=int(min(255.0, c.b * k)), a=c.a
    );
}

impl tri(x1: float, y1: float, x2: float, y2: float, x3: float, y3: float, c: Color) {
    cross = (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1);
    if cross < 0.0 {
        DrawTriangle(Vector2(x=x1, y=y1), Vector2(x=x2, y=y2), Vector2(x=x3, y=y3), c);
    } else {
        DrawTriangle(Vector2(x=x1, y=y1), Vector2(x=x3, y=y3), Vector2(x=x2, y=y2), c);
    }
}

impl draw_pool(water: Color, clock: float) {
    DrawRectangleGradientV(0, 0, int(POOL_W), int(POOL_H), shade(water, 1.25), shade(water, 0.55));
    for i in range(7) {
        sx = 60.0 + i * 140.0 + sin(clock * 0.4 + i) * 30.0;
        DrawRectangleGradientV(
            int(sx),
            int(SURFACE),
            40,
            int(POOL_H - SURFACE),
            Color(r=255, g=255, b=255, a=22),
            Color(r=255, g=255, b=255, a=0),
        );
    }
    DrawRectangle(0, 0, int(POOL_W), int(SURFACE), shade(water, 0.35));
    for i in range(24) {
        wx = i * 42.0;
        wy = SURFACE + sin(clock * 2.0 + i * 0.8) * 3.0;
        DrawCircle(int(wx), int(wy), 24.0, shade(water, 1.35));
    }
    DrawRectangle(0, 0, int(POOL_W), int(SURFACE) - 6, shade(water, 0.35));
    sand = Color(r=214, g=190, b=140, a=255);
    DrawEllipse(int(POOL_W * 0.2), int(POOL_H), 260.0, 34.0, sand);
    DrawEllipse(int(POOL_W * 0.7), int(POOL_H), 340.0, 40.0, shade(sand, 0.9));
    rock = Color(r=92, g=88, b=96, a=255);
    DrawEllipse(110, int(POOL_H) - 18, 60.0, 34.0, rock);
    DrawEllipse(820, int(POOL_H) - 14, 80.0, 30.0, shade(rock, 1.2));
    weed = Color(r=46, g=139, b=87, a=255);
    for (k, base) in enumerate([180.0, 205.0, 560.0, 600.0, 760.0]) {
        px = base;
        py = POOL_H - 8.0;
        for s in range(6) {
            nx = base + sin(clock * 1.5 + k + s * 0.7) * (4.0 + s * 3.0);
            ny = py - 18.0;
            DrawLineEx(Vector2(x=px, y=py), Vector2(x=nx, y=ny), 7.0 - s, weed);
            px = nx;
            py = ny;
        }
    }
}

impl draw_fish(fish: Fish) {
    if not fish.is_shown() {
        return;
    }
    r = fish.radius;
    f = fish.facing;
    body = Color(r=255, g=150, b=40, a=255);
    tri(
        fish.x - f * r * 0.7,
        fish.y,
        fish.x - f * r * 1.7,
        fish.y - r * 0.75,
        fish.x - f * r * 1.7,
        fish.y + r * 0.75,
        shade(body, 0.85),
    );
    tri(
        fish.x - f * r * 0.1,
        fish.y - r * 0.6,
        fish.x - f * r * 0.6,
        fish.y - r * 1.15,
        fish.x + f * r * 0.4,
        fish.y - r * 0.6,
        shade(body, 0.8),
    );
    DrawEllipse(int(fish.x), int(fish.y), r * 1.15, r * 0.8, body);
    DrawEllipse(
        int(fish.x - f * r * 0.15),
        int(fish.y),
        r * 0.12,
        r * 0.7,
        Color(r=255, g=255, b=255, a=170),
    );
    ex = fish.x + f * r * 0.55;
    ey = fish.y - r * 0.2;
    DrawCircleV(Vector2(x=ex, y=ey), r * 0.22, Color(r=255, g=255, b=255, a=255));
    DrawCircleV(Vector2(x=ex + f * r * 0.06, y=ey), r * 0.11, Color(r=20, g=20, b=30, a=255));
}

impl draw_food(food: Food) {
    fx = food.shown_x();
    DrawCircleV(Vector2(x=fx, y=food.y), food.radius, Color(r=140, g=200, b=60, a=255));
    DrawCircleV(
        Vector2(x=fx - 2.0, y=food.y - 2.0), food.radius * 0.4, Color(r=220, g=250, b=160, a=255)
    );
}

impl tint_color(t: Tint) -> Color {
    return Color(r=t.r, g=t.g, b=t.b, a=255);
}

impl draw_jelly(jelly: Jelly, clock: float) {
    jy = jelly.y();
    r = jelly.radius;
    pulse = 1.0 + sin(clock * 4.0 + jelly.phase) * 0.06;
    limb = Color(r=255, g=170, b=220, a=170);
    for k in range(5) {
        px = jelly.x - r * 0.7 + k * r * 0.35;
        py = jy;
        for s in range(5) {
            nx = px + sin(clock * 3.0 + k + s * 0.9) * 3.0;
            ny = py + r * 0.32;
            DrawLineEx(Vector2(x=px, y=py), Vector2(x=nx, y=ny), 3.0, limb);
            px = nx;
            py = ny;
        }
    }
    DrawCircleSector(
        Vector2(x=jelly.x, y=jy), r * pulse, 180.0, 360.0, 24, Color(r=255, g=120, b=200, a=210)
    );
    DrawEllipse(int(jelly.x), int(jy), r * pulse, r * 0.22, Color(r=230, g=90, b=180, a=230));
    DrawCircleV(
        Vector2(x=jelly.x - r * 0.35, y=jy - r * 0.5), r * 0.18, Color(r=255, g=220, b=245, a=200)
    );
}
