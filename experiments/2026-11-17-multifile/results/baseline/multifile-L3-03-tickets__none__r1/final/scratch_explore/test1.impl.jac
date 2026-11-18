impl Event.price_for {
    if tier == Tier.STANDARD {
        return self.base_price;
    }
    return self.base_price * 2;
}
