impl Event.price_for {
    if tier == Tier.VIP {
        return self.base_price * 2;
    }
    return self.base_price;
}
