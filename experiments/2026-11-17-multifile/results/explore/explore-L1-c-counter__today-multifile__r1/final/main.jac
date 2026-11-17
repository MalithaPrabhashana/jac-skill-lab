import from stats { record, total, count_for, reset }
import from report { summary }

with entry:__main__ {
    tracked_paths: list[str] = ["/home", "/about", "/home"];
    for p in tracked_paths {
        record(p);
    }

    home: str = "/home";
    about: str = "/about";

    print(f"total requests: {total()}");
    print(f"{home}: {count_for(home)}");
    print(f"{about}: {count_for(about)}");
    print(summary([home, about]));

    reset();

    print("after reset:");
    print(f"total requests: {total()}");
    print(f"{home}: {count_for(home)}");
    print(f"{about}: {count_for(about)}");
    print(summary([home, about]));
}
