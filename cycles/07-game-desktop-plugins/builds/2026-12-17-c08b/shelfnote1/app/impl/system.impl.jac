impl open_command(path: str, platform: str) -> list[str] {
    if platform == "darwin" {
        return ["open", path];
    }
    if platform == "win32" {
        return ["cmd", "/c", "start", "", path];
    }
    return ["xdg-open", path];
}

impl open_in_system(path: str) {
    if not os.path.isfile(path) {
        raise FileNotFoundError(path);
    }
    subprocess.Popen(
        open_command(path, sys.platform),
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    );
}
