import from domain.nodes { Product }

def fmt_product(p: Product) -> str {
    return f"{p.name}: {p.stock} on hand (minimum {p.minimum})";
}

def fmt_report(title: str, products: list[Product]) -> str {
    if not products {
        return f"{title}: none";
    }
    lines = [title + ":"];
    for p in products {
        lines.append("  - " + fmt_product(p));
    }
    return "\n".join(lines);
}
