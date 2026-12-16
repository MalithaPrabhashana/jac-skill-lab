import from stdjac { ByChoice, ByChooser }

node City {
    has name: str;
}

edge Road: City --> City {
    has km: int = 0;
}

sem City = "A city on the map.";
sem Road = "A road from one city to the next.";
sem Road.km = "Its length in kilometres.";

"""The length of the road that leads to an option."""
def km_of(option: dict[str, any]) -> int {
    return option["edges"][0]["fields"]["km"];
}

"""A chooser that asks no model: the two options whose roads are shortest."""
obj Nearest(ByChooser) {
    def choose(choice: ByChoice) -> list[int] {
        print(choice.name);
        print("asker:", choice.asker);
        print("at:", choice.at);
        for option in choice.options {
            print(option);
        }
        near = sorted(choice.options, key=km_of);
        return [o["option"] for o in near[:2]];
    }
}

walker Tour {
    has seen: list[str] = [];

    can arrive with City entry {
        self.seen.append(here.name);
        visit [->:Road:->] by Nearest() else {
            print("no road leaves", here.name);
        }
    }
}

sem Tour = "Sees the cities nearest to where it is.";
sem Tour.seen = "The cities seen so far.";

with entry {
    a = City(name="a");
    a +>:Road(km=30):+> City(name="b");
    a +>:Road(km=10):+> City(name="c");
    a +>:Road(km=20):+> City(name="d");
    print((a spawn Tour()).seen);
}
