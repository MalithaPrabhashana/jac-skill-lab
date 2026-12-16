impl draw_tri(a: Vector2, b: Vector2, c: Vector2, tint: Color) {
    DrawTriangle(a, b, c, tint);
    DrawTriangle(a, c, b, tint);
}

impl draw_pool(clock: float, level: int) {
    water = WATERS[(level - 1) % len(WATERS)];
    DrawRectangleGradientV(0, 0, int(POOL_W), int(POOL_H), water.top, water.deep);
    for i in range(14) {
        bx = (i * 71) % int(POOL_W - 40.0);
        rise = (clock * (20.0 + float(i % 5) * 9.0) + float(i * 97)) % (POOL_H - TOP);
        DrawCircle(
            bx + 20, int(POOL_H - rise), 2.0 + float(i % 3), Color(r=200, g=235, b=255, a=70)
        );
    }
    DrawRectangle(0, int(POOL_H) - 14, int(POOL_W), 14, Color(r=194, g=170, b=110, a=255));
    for j in range(24) {
        DrawCircle(j * 41 + 12, int(POOL_H) - 14, 9.0, Color(r=176, g=150, b=96, a=255));
    }
}

impl draw_fish(fish: Fish, blink: bool) {
    if blink {
        return;
    }
    s = fish.size;
    f = fish.facing;
    body = Color(r=255, g=150, b=60, a=255);
    tail_x = fish.x - f * s * 0.9;
    draw_tri(
        Vector2(x=tail_x, y=fish.y),
        Vector2(x=tail_x - f * s * 0.8, y=fish.y - s * 0.7),
        Vector2(x=tail_x - f * s * 0.8, y=fish.y + s * 0.7),
        Color(r=240, g=110, b=40, a=255),
    );
    DrawEllipse(int(fish.x), int(fish.y), s * 1.1, s * 0.7, body);
    DrawEllipse(
        int(fish.x + f * s * 0.1),
        int(fish.y + s * 0.2),
        s * 0.7,
        s * 0.35,
        Color(r=255, g=200, b=130, a=255),
    );
    eye_x = int(fish.x + f * s * 0.55);
    eye_y = int(fish.y - s * 0.18);
    DrawCircle(eye_x, eye_y, max(2.0, s * 0.2), Color(r=255, g=255, b=255, a=255));
    DrawCircle(eye_x + int(f * s * 0.06), eye_y, max(1.0, s * 0.1), Color(r=20, g=20, b=30, a=255));
}

impl draw_food(food: Food) {
    fx = int(food.drawn_x());
    fy = int(food.y);
    if food.points > 10 {
        DrawEllipse(
            fx, fy, food.radius * 1.2, food.radius * 0.8, Color(r=255, g=120, b=150, a=255)
        );
        DrawCircle(fx + int(food.radius * 0.6), fy - 2, 2.0, Color(r=60, g=20, b=30, a=255));
    } else {
        DrawCircle(fx, fy, food.radius, Color(r=230, g=190, b=90, a=255));
        DrawCircle(fx - 1, fy - 1, food.radius * 0.4, Color(r=255, g=235, b=170, a=255));
    }
}

impl draw_jelly(jelly: Jelly) {
    jy = jelly.y();
    r = jelly.radius;
    pulse = 1.0 + sin(jelly.age * 5.0) * 0.08;
    for k in range(4) {
        tx = jelly.x - r * 0.6 + float(k) * r * 0.4;
        for seg in range(4) {
            y1 = jy + float(seg) * r * 0.35;
            y2 = y1 + r * 0.35;
            x1 = tx + sin(jelly.age * 4.0 + float(seg + k)) * 3.0;
            x2 = tx + sin(jelly.age * 4.0 + float(seg + k + 1)) * 3.0;
            DrawLineEx(
                Vector2(x=x1, y=y1), Vector2(x=x2, y=y2), 2.0, Color(r=240, g=150, b=230, a=170)
            );
        }
    }
    DrawCircleSector(
        Vector2(x=jelly.x, y=jy), r * pulse, 180.0, 360.0, 24, Color(r=240, g=130, b=220, a=210)
    );
    DrawEllipse(int(jelly.x), int(jy), r * pulse, r * 0.22, Color(r=200, g=90, b=190, a=230));
    DrawCircle(
        int(jelly.x - r * 0.35), int(jy - r * 0.5), r * 0.18, Color(r=255, g=220, b=250, a=200)
    );
}

impl draw_world(game: Game) {
    draw_pool(game.clock, game.level);
    for food in game.foods {
        draw_food(food);
    }
    for jelly in game.jellies {
        draw_jelly(jelly);
    }
    draw_fish(game.fish, game.blinking());
}
