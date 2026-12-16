# left.jac
import from . { right }

comptime if hasattr(right, "second") {
    def first -> int {
        return 1;
    }
}

# right.jac
import from . { left }

comptime if hasattr(left, "first") {
    def second -> int {
        return 2;
    }
}
