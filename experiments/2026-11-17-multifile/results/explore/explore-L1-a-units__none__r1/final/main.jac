import from converters { Reading, convert_reading }

with entry {
    readings = [
        Reading(value=0.0, unit="C"),
        Reading(value=100.0, unit="C"),
        Reading(value=5.0, unit="km"),
        Reading(value=10.0, unit="lb")
    ];

    print("value\tunit\t->\tvalue\tunit");
    for r in readings {
        converted = convert_reading(r);
        print(f"{r.value}\t{r.unit}\t->\t{round(converted.value, 3)}\t{converted.unit}");
    }
}
