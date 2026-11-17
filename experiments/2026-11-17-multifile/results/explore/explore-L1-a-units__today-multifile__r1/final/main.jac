import from converters { Reading, convert_reading }

with entry:__main__ {
    readings: list[Reading] = [
        Reading(value=0.0, unit="C"),
        Reading(value=100.0, unit="C"),
        Reading(value=10.0, unit="km"),
        Reading(value=5.0, unit="mi"),
        Reading(value=70.0, unit="kg"),
        Reading(value=150.0, unit="lb"),
    ];

    print("value\tunit\t->\tvalue\tunit");
    for r in readings {
        converted: Reading = convert_reading(r);
        print(f"{r.value}\t{r.unit}\t->\t{converted.value:.2f}\t{converted.unit}");
    }
}
