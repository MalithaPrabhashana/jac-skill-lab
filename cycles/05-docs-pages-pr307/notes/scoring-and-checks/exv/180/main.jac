node Room {
    has name: str;

    can count with Explorer entry {
        visitor.rooms += 1;
        print("  counted", self.name);
    }
}

walker Explorer {
    has rooms: int = 0;

    can start with Root entry {
        visit [-->];
    }

    can enter with Room entry {
        print("enter", here.name);
        report here.name;
        visit [-->];
    }

    can leave with Room exit {
        print("leave", here.name);
    }

    can done with exit {
        print("done after", self.rooms, "rooms");
    }
}

with entry {
    hall = root ++> Room(name="hall");
    kitchen = hall ++> Room(name="kitchen");
    hall ++> Room(name="cellar");
    kitchen ++> Room(name="pantry");
    w = root spawn Explorer();
    print(w.reports);
}
