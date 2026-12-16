impl listen -> str {
    ready = threading.Event();
    heard: list[str] = [];
    def listening(address: str) {
        heard.append(address);
        ready.set();
    }
    def serving {
        serve("127.0.0.1:0", listening);
    }
    threading.Thread(target=serving, daemon=True).start();
    if not ready.wait(30.0) or not heard {
        print("shelfnote: the windows' pages could not be served", file=sys.stderr);
        sys.exit(1);
    }
    return heard[0];
}
