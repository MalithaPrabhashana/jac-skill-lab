node Counter {
    has value: int = 0;
}

def:priv get_or_create_counter -> Counter {
    existing = [root -->][?:Counter];
    if len(existing) > 0 {
        return existing[0];
    }
    return root ++> Counter();
}

def:pub get_count -> int {
    return get_or_create_counter().value;
}

def:pub increment -> int {
    counter = get_or_create_counter();
    counter.value = counter.value + 1;
    return counter.value;
}

def:pub reset -> int {
    counter = get_or_create_counter();
    counter.value = 0;
    return counter.value;
}

def:pub app -> JsxElement {
    has count: int = 0;

    async def load {
        count = await get_count();
    }

    can with entry {
        load();
    }

    async def handle_increment {
        count = await increment();
    }

    async def handle_reset {
        count = await reset();
    }

    <div style={{"fontFamily": "sans-serif", "textAlign": "center", "marginTop": "4rem"}}>
        <h1>{f"Count: {count}"}</h1>
        <button onClick={handle_increment}>{"Add one"}</button>
        {" "}
        <button onClick={handle_reset}>{"Reset"}</button>
    </div>
}
