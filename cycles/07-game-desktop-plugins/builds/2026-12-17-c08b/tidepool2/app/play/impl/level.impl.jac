impl Tint.blend(other: Tint, t: float) -> Tint {
    k = max(0.0, min(1.0, t));
    return Tint(
        r=int(self.r + (other.r - self.r) * k),
        g=int(self.g + (other.g - self.g) * k),
        b=int(self.b + (other.b - self.b) * k),
    );
}

impl level_of(n: int) -> Level {
    return LEVELS[max(1, min(len(LEVELS), n)) - 1];
}
