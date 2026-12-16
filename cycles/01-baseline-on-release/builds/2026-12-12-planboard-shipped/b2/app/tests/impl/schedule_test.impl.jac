impl dates(planned: Schedule) -> dict[str, tuple[str, str]] {
    return {
        slot.item.name: (str(planned.first_day(slot)), str(planned.last_day(slot)))
        for slot in planned.slots
    };
}

impl longest(planned: Schedule) -> list[str] {
    return [slot.item.name for slot in planned.slots if slot.room == 0];
}
