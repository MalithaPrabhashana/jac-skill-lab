"""Shared test fixtures for the kitchen order system."""

import from core.models { Station }
import from menu { add_dish }

def seed_menu {
    add_dish("burger", 900, Station.GRILL);
    add_dish("steak", 2500, Station.GRILL);
    add_dish("fries", 400, Station.FRY);
    add_dish("salad", 700, Station.COLD);
    add_dish("soda", 300, Station.COLD);
}
