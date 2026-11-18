"""Unit conversion helpers: Celsius/Fahrenheit, km/miles, kg/pounds."""

def celsius_to_fahrenheit(celsius: float) -> float {
    return celsius * 9.0 / 5.0 + 32.0;
}

def fahrenheit_to_celsius(fahrenheit: float) -> float {
    return (fahrenheit - 32.0) * 5.0 / 9.0;
}

def km_to_miles(km: float) -> float {
    return km * 0.621371;
}

def miles_to_km(miles: float) -> float {
    return miles / 0.621371;
}

def kg_to_pounds(kg: float) -> float {
    return kg * 2.20462;
}

def pounds_to_kg(pounds: float) -> float {
    return pounds / 2.20462;
}

obj Reading {
    has value: float;
    has unit: str;
}

def convert_reading(reading: Reading) -> Reading {
    if reading.unit == "C" {
        return Reading(value=celsius_to_fahrenheit(reading.value), unit="F");
    } elif reading.unit == "F" {
        return Reading(value=fahrenheit_to_celsius(reading.value), unit="C");
    } elif reading.unit == "km" {
        return Reading(value=km_to_miles(reading.value), unit="mi");
    } elif reading.unit == "mi" {
        return Reading(value=miles_to_km(reading.value), unit="km");
    } elif reading.unit == "kg" {
        return Reading(value=kg_to_pounds(reading.value), unit="lb");
    } else {
        return Reading(value=pounds_to_kg(reading.value), unit="kg");
    }
}
