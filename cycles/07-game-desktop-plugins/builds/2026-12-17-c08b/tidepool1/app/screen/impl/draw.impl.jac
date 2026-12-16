impl shade(c: Color, k: float) -> Color {
    return Color(
        r=int(min(255.0, c.r * k)), g=int(min(255.0, c.g * k)), b=int(min(255.0, c.b * k)), a=c.a
    );
}

impl tri(ax: float, ay: float, x1: float, y1: float, x2: float, y2: float, c: Color) {
    cross = (x1 - ax) * (y2 - ay) - (y1 - ay) * (x2 - ax);
    if cross < 0.0 {
        DrawTriangle(Vector2(x=ax, y=ay), Vector2(x=x1, y=y1), Vector2(x=x2, y=y2), c);
    } else {
        DrawTriangle(Vector2(x=ax, y=ay), Vector2(x=x2, y=y2), Vector2(x=x1, y=y1), c);
    }
}

impl draw_pool(water: Color, clock: float) {
    DrawRectangleGradientV(0, 0, int(POOL_W), int(POOL_H), shade(water, 1.25), shade(water, 0.55));
    DrawRectangle(
        0, int(FLOOR), int(POOL_W), int(POOL_H - FLOOR), Color(r=214, g=190, b=140, a=255)
    );
    for i in range(12) {
        bx = (i * 83 + 40) % int(POOL_W);
        rise = (clock * (18.0 + i * 3) + i * 57) % POOL_H;
        DrawCircle(bx, int(POOL_H - rise), 2.0 + (i % 3), Color(r=255, g=255, b=255, a=60));
    }
}

impl draw_fish(fish: Fish, body: Color) {
    r = fish.size;
    f = fish.facing;
    tail = fish.x - f * r * 0.9;
    tri(
        tail,
        fish.y,
        tail - f * r * 0.8,
        fish.y - r * 0.7,
        tail - f * r * 0.8,
        fish.y + r * 0.7,
        shade(body, 0.8),
    );
    DrawEllipse(int(fish.x), int(fish.y), r * 1.15, r * 0.8, body);
    tri(
        fish.x - f * r * 0.2,
        fish.y - r * 0.7,
        fish.x + f * r * 0.3,
        fish.y - r * 0.7,
        fish.x - f * r * 0.4,
        fish.y - r * 1.15,
        shade(body, 0.8),
    );
    DrawCircleV(
        Vector2(x=fish.x + f * r * 0.55, y=fish.y - r * 0.2),
        r * 0.2,
        Color(r=255, g=255, b=255, a=255),
    );
    DrawCircleV(
        Vector2(x=fish.x + f * r * 0.62, y=fish.y - r * 0.2),
        r * 0.1,
        Color(r=20, g=20, b=30, a=255),
    );
}

impl draw_food(food: Food) {
    DrawCircleV(Vector2(x=food.x, y=food.y), food.radius, Color(r=120, g=200, b=90, a=255));
    DrawCircleV(
        Vector2(x=food.x - 2.0, y=food.y - 2.0),
        food.radius * 0.4,
        Color(r=200, g=240, b=170, a=255),
    );
}

impl draw_jelly(jelly: Jelly, clock: float) {
    pink = Color(r=240, g=130, b=210, a=200);
    pale = Color(r=255, g=200, b=240, a=150);
    r = jelly.radius;
    pulse = 1.0 + 0.08 * sin(clock * 5.0 + jelly.phase);
    for i in range(4) {
        tx = jelly.x - r * 0.6 + i * r * 0.4;
        ty = jelly.y;
        for k in range(4) {
            wave = sin(clock * 4.0 + jelly.phase + i + k * 0.9) * 3.0;
            DrawLineEx(Vector2(x=tx, y=ty), Vector2(x=tx + wave, y=ty + 7.0), 2.0, pale);
            tx += wave;
            ty += 7.0;
        }
    }
    DrawCircleSector(Vector2(x=jelly.x, y=jelly.y), r * pulse, 180.0, 360.0, 20, pink);
    DrawCircleV(Vector2(x=jelly.x - r * 0.35, y=jelly.y - r * 0.45), r * 0.18, pale);
}

impl water_for(level: int) -> Color {
    waters = [
        Color(r=40, g=140, b=180, a=255),
        Color(r=30, g=150, b=130, a=255),
        Color(r=70, g=100, b=170, a=255),
        Color(r=110, g=80, b=150, a=255),
        Color(r=20, g=70, b=110, a=255),
    ];
    return waters[max(0, min(level, len(waters)) - 1)];
}

impl draw_game(game: Game) {
    draw_pool(water_for(game.level), game.clock);
    for food in game.foods {
        draw_food(food);
    }
    for jelly in game.jellies {
        draw_jelly(jelly, game.clock);
    }
    if game.phase == Phase.TITLE {
        return;
    }
    if game.guard <= 0.0 or int(game.guard * 10.0) % 2 == 0 {
        draw_fish(game.fish, Color(r=255, g=150, b=60, a=255));
    }
}
