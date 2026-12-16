test "food sinks at its speed" {
    food = Food(x=100.0, y=50.0, speed=80.0);
    food.drift(0.5);
    assert food.y == 90.0;
}

test "food sways about where it fell" {
    food = Food(x=100.0, y=50.0, speed=80.0);
    xs = [];
    for _ in range(40) {
        food.drift(0.05);
        xs.append(food.shown_x());
    }
    assert min(xs) < 100.0 and max(xs) > 100.0;
    assert max(xs) - min(xs) <= 20.0 + 0.001;
}

test "food is gone once below the bottom" {
    food = Food(x=100.0, y=POOL_H - 20.0, speed=100.0);
    assert not food.is_gone();
    food.drift(0.5);
    assert food.is_gone();
}

test "food touches a fish it overlaps and not one far off" {
    fish = Fish(x=200.0, y=200.0);
    assert Food(x=200.0 + fish.radius, y=200.0, speed=0.0).touches(fish);
    assert not Food(x=300.0, y=200.0, speed=0.0).touches(fish);
}
