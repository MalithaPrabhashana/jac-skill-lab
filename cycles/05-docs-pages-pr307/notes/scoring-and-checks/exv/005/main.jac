with entry {
    with open("receipt.png", "rb") as f {
        scan = File(f.read(), "image/png");
    }
    print(scan.size, scan.ctype, len(scan.read()));
}
