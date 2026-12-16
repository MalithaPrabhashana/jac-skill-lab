impl shade(rgb: tuple[int, int, int], k: float, alpha: int = 255) -> Color {
    (r, g, b) = rgb;
    return Color(r=min(255, int(r * k)), g=min(255, int(g * k)), b=min(255, int(b * k)), a=alpha);
}

impl triangle(a: Vector2, b: Vector2, c: Vector2, tint: Color) {
    turn = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);
    if turn < 0.0 {
        DrawTriangle(a, b, c, tint);
    } else {
        DrawTriangle(a, c, b, tint);
    }
}

impl draw_water(level: int, clock: float) {
    rgb = WATERS[min(max(level, 1), len(WATERS)) - 1];
    DrawRectangleGradientV(0, 0, int(WIDTH), int(HEIGHT), shade(rgb, 1.35), shade(rgb, 0.55));
    for i in range(7) {
        sway = sin(clock * 0.6 + i * 1.7) * 40.0;
        x = int(i * 150.0 + 40.0 + sway);
        DrawRectangle(x, int(SURFACE), 26, int(FLOOR - SURFACE), shade(rgb, 1.6, 18));
    }
    for i in range(14) {
        rise = (clock * (22.0 + i * 3.0) + i * 97.0) % (FLOOR - SURFACE);
        bx = (i * 71.0 + 30.0) % WIDTH + sin(clock * 2.0 + i) * 6.0;
        DrawCircle(int(bx), int(FLOOR - rise), 2.0 + i % 3, shade(rgb, 2.2, 70));
    }
}

impl draw_floor(clock: float) {
    sand = Color(r=214, g=190, b=140, a=255);
    DrawRectangle(0, int(FLOOR), int(WIDTH), int(HEIGHT - FLOOR), sand);
    for i in range(24) {
        DrawCircle(int(i * 41.0 + 12.0), int(FLOOR + 4.0), 10.0 + (i * 7) % 6, sand);
    }
    for i in range(9) {
        root_x = i * 113.0 + 50.0;
        weed = Color(r=40, g=140 + (i * 13) % 50, b=80, a=255);
        prev = Vector2(x=root_x, y=FLOOR + 6.0);
        for k in range(1, 7) {
            bend = sin(clock * 1.4 + i + k * 0.6) * k * 2.2;
            point = Vector2(x=root_x + bend, y=FLOOR + 6.0 - k * 13.0);
            DrawLineEx(prev, point, 6.0 - k * 0.6, weed);
            prev = point;
        }
    }
    rock = Color(r=110, g=105, b=100, a=255);
    DrawEllipse(170, int(FLOOR + 6.0), 46.0, 22.0, rock);
    DrawEllipse(700, int(FLOOR + 8.0), 60.0, 26.0, rock);
    DrawEllipse(735, int(FLOOR + 2.0), 30.0, 16.0, Color(r=130, g=125, b=118, a=255));
}

impl draw_fish(fish: Fish, clock: float, shown: bool) {
    if not shown {
        return;
    }
    r = fish.radius;
    f = fish.facing;
    wag = sin(clock * 12.0) * r * 0.18;
    body = Color(r=255, g=150, b=60, a=255);
    fin = Color(r=235, g=105, b=40, a=255);
    triangle(
        Vector2(x=fish.x - f * r * 1.1, y=fish.y),
        Vector2(x=fish.x - f * r * 2.0, y=fish.y - r * 0.85 + wag),
        Vector2(x=fish.x - f * r * 2.0, y=fish.y + r * 0.85 + wag),
        fin,
    );
    triangle(
        Vector2(x=fish.x - f * r * 0.5, y=fish.y - r * 0.6),
        Vector2(x=fish.x + f * r * 0.3, y=fish.y - r * 0.7),
        Vector2(x=fish.x - f * r * 0.3, y=fish.y - r * 1.25),
        fin,
    );
    DrawEllipse(int(fish.x), int(fish.y), r * 1.35, r * 0.9, body);
    DrawEllipse(
        int(fish.x - f * r * 0.15),
        int(fish.y + r * 0.3),
        r * 0.9,
        r * 0.35,
        Color(r=255, g=205, b=140, a=255),
    );
    eye = Vector2(x=fish.x + f * r * 0.7, y=fish.y - r * 0.25);
    DrawCircleV(eye, r * 0.24, Color(r=255, g=255, b=255, a=255));
    DrawCircleV(Vector2(x=eye.x + f * r * 0.06, y=eye.y), r * 0.12, Color(r=20, g=20, b=30, a=255));
    gill = cos(clock * 3.0) * 0.05 + 0.4;
    DrawLineEx(
        Vector2(x=fish.x + f * r * gill, y=fish.y - r * 0.45),
        Vector2(x=fish.x + f * r * (gill - 0.1), y=fish.y + r * 0.35),
        2.0,
        fin,
    );
}

impl draw_food(food: Food) {
    DrawCircle(int(food.x), int(food.y), food.radius + 1.5, Color(r=120, g=60, b=20, a=110));
    DrawCircle(int(food.x), int(food.y), food.radius, Color(r=240, g=170, b=70, a=255));
    DrawCircle(
        int(food.x - food.radius * 0.35),
        int(food.y - food.radius * 0.35),
        food.radius * 0.35,
        Color(r=255, g=235, b=180, a=255),
    );
}

impl draw_jelly(jelly: Jelly) {
    pulse = 1.0 + sin(jelly.age * jelly.pace * 2.0) * 0.08;
    r = jelly.radius * pulse;
    skirt = Color(r=255, g=120, b=190, a=150);
    for i in range(5) {
        base_x = jelly.x - r * 0.75 + i * r * 0.375;
        prev = Vector2(x=base_x, y=jelly.y);
        for k in range(1, 6) {
            wave = sin(jelly.age * 4.0 + i * 1.3 + k * 0.9) * 3.5;
            point = Vector2(x=base_x + wave, y=jelly.y + k * r * 0.32);
            DrawLineEx(prev, point, 2.5, skirt);
            prev = point;
        }
    }
    center = Vector2(x=jelly.x, y=jelly.y + 1.0);
    DrawCircleSector(center, r, 180.0, 360.0, 24, Color(r=255, g=150, b=210, a=215));
    DrawCircleSector(center, r * 0.62, 180.0, 360.0, 18, Color(r=255, g=200, b=235, a=200));
    DrawEllipse(int(jelly.x), int(jelly.y + 1.0), r, r * 0.18, Color(r=235, g=110, b=180, a=230));
}

impl draw_tide(level: int, rise: float, clock: float) {
    rgb = WATERS[min(max(level, 1), len(WATERS)) - 1];
    top = FLOOR - (FLOOR - SURFACE) * min(max(rise, 0.0), 1.0);
    DrawRectangle(0, int(top), int(WIDTH), int(FLOOR - top), shade(rgb, 0.9, 200));
    for i in range(33) {
        crest = sin(clock * 5.0 + i * 0.8) * 5.0;
        DrawCircle(i * 30, int(top + crest), 17.0, shade(rgb, 0.9, 200));
        DrawCircle(i * 30 + 10, int(top + crest - 8.0), 4.0, shade(rgb, 2.4, 160));
    }
}
