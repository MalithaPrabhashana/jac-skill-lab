node City {
    has name: str;
}

walker Tour {
    can arrive with City entry {
        visit [-->][?:City] by llm(select=(1, 3), intent="See the oldest towns first.") else {
            print("the tour ends at", here.name);
        }
    }
}
