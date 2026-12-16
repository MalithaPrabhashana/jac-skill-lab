import from "@jac/runtime" { createContext, useContext }

obj Session {
    has who: str,
        overview: Overview,
        reload: Callable[[], Coroutine[any, any, None]],
        theme: str,
        flip: Callable[[], None],
        leave: Callable[[], Coroutine[any, any, None]];
}

glob Shared: any = createContext(None);

def use_session -> Session;

def clock_offset -> int;
