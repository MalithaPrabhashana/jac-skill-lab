# expect: E2290
glob LINUX: bool = True;

comptime if LINUX {
    def kernel -> str {
        return "linux";
    }
}
