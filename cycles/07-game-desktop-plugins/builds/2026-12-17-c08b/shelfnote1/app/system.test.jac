test "macOS opens a file with open" {
    assert open_command("/tmp/a b.pdf", "darwin") == ["open", "/tmp/a b.pdf"];
}

test "Linux opens a file with xdg-open" {
    assert open_command("/tmp/x.txt", "linux") == ["xdg-open", "/tmp/x.txt"];
}

test "Windows opens a file through start" {
    assert open_command("C:\\x.txt", "win32") == ["cmd", "/c", "start", "", "C:\\x.txt"];
}

test "a file that is not there is not opened" {
    try {
        open_in_system("/no/such/file/at/all.txt");
        assert False, "opened a missing file";
    } except FileNotFoundError {}
}
