node City {
    has name: str;
}

edge Road: City --> City {
    has km: int = 0;

    can toll with Trip entry {
        visitor.paid += self.km;
    }
}

walker Trip {
    has paid: int = 0;

    can at_city with City entry {
        print("at", here.name);
        visit [edge ->:Road:->];
    }

    can on_road with Road entry {
        print("  on a road of", here.km, "km");
        visit [-->];
    }
}

with entry {
    p = City(name="Pella");
    q = p +>:Road(km=5):+> City(name="Quincy");
    q +>:Road(km=7):+> City(name="Rolla");
    t = p spawn Trip();
    print("paid", t.paid);
}
