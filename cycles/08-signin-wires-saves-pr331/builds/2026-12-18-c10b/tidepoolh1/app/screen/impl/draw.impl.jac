impl draw_pool(level: int) {
    water = level_of(level).water;
    DrawRectangle(0, 0, 960, 640, Color(r=water[0], g=water[1], b=water[2], a=255));
    DrawRectangle(0, 600, 960, 40, Color(r=230, g=205, b=150, a=255));
}

impl draw_food(food: Food) {
    DrawCircleV(Vector2(x=food.x, y=food.y), FOOD_R, Color(r=120, g=190, b=80, a=255));
}

impl draw_jelly(jelly: Jelly) {
    cx = jelly.x;
    cy = jelly.y();
    pink = Color(r=230, g=120, b=200, a=235);
    DrawCircleV(Vector2(x=cx, y=cy), JELLY_R, pink);
    for k in range(4) {
        tx = cx + (k - 1.5) * 9.0;
        DrawLineEx(
            Vector2(x=tx, y=cy + 10.0), Vector2(x=tx + (k - 1.5) * 3.0, y=cy + 42.0), 2.0, pink
        );
    }
}

impl draw_fish(fish: Fish) {
    r = fish.radius();
    cx = fish.x;
    cy = fish.y;
    tail_x = cx - fish.hx * r * 0.8;
    tail_y = cy - fish.hy * r * 0.8;
    px = -fish.hy;
    py = fish.hx;
    orange = Color(r=255, g=140, b=60, a=255);
    DrawTriangle(
        Vector2(x=tail_x - px * r * 0.5, y=tail_y - py * r * 0.5),
        Vector2(x=tail_x - fish.hx * r * 0.9, y=tail_y - fish.hy * r * 0.9),
        Vector2(x=tail_x + px * r * 0.5, y=tail_y + py * r * 0.5),
        orange,
    );
    DrawCircleV(Vector2(x=cx, y=cy), r, orange);
    DrawCircleV(Vector2(x=cx + fish.hx * r * 0.5, y=cy + fish.hy * r * 0.5), r * 0.22, BLACK);
}

impl draw_game(game: Game) {
    for food in game.foods {
        draw_food(food);
    }
    for jelly in game.jellies {
        draw_jelly(jelly);
    }
    blink_off = game.hurt > 0.0 and int(game.hurt * 8.0) % 2 == 0;
    if not blink_off {
        draw_fish(game.fish);
    }
}
