obj Receipt {
    has shop: str,
        total: float;
}

def read_receipt(scan: File) -> Receipt by llm();

sem read_receipt.scan = "A photo of the till receipt.";

node Photo {
    has image: File,
        caption: str;
}

def pick_cover(album: list[Photo]) -> int by llm();
