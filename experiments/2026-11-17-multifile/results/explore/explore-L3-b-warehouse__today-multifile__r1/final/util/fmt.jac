import from domain.nodes { Product }

def format_product_line(product: Product) -> str {
    return f"  - {product.name}: stock={product.stock}, min={product.min_level}";
}

def format_report(title: str, products: list[Product]) -> str {
    if len(products) == 0 {
        return f"{title}\n  (none)";
    }
    lines: list[str] = [format_product_line(p) for p in products];
    return title + "\n" + "\n".join(lines);
}
