obj Reading {
    has value: float;
    has unit: str;
}

def celsius_to_fahrenheit(c: float) -> float {
    return c * 9.0 / 5.0 + 32.0;
}

def fahrenheit_to_celsius(f: float) -> float {
    return (f - 32.0) * 5.0 / 9.0;
}

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}

def miles_to_km(mi: float) -> float {
    return mi / 0.621371;
}

def kg_to_lb(kg: float) -> float {
    return kg * 2.20462;
}

def lb_to_kg(lb: float) -> float {
    return lb / 2.20462;
}

def convert_reading(r: Reading) -> Reading {
    match r.unit {
        case "C":
            return Reading(value=celsius_to_fahrenheit(r.value), unit="F");
        case "F":
            return Reading(value=fahrenheit_to_celsius(r.value), unit="C");
        case "km":
            return Reading(value=km_to_miles(r.value), unit="mi");
        case "mi":
            return Reading(value=miles_to_km(r.value), unit="km");
        case "kg":
            return Reading(value=kg_to_lb(r.value), unit="lb");
        case "lb":
            return Reading(value=lb_to_kg(r.value), unit="kg");
        case _:
            return r;
    }
}
