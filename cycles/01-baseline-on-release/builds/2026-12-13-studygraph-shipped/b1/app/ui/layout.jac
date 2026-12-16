import from "d3-force" { forceCollide, forceLink, forceManyBody, forceSimulation, forceX, forceY }

obj Spot {
    has x: float,
        y: float;
}

obj View {
    has x: float,
        y: float,
        k: float;
}

def arrange(concepts: list[ConceptCard], links: list[LinkCard]) -> dict[str, Spot];

def fitting(spots: dict[str, Spot], width: float, height: float) -> View;

def label_lines(name: str) -> list[str];
