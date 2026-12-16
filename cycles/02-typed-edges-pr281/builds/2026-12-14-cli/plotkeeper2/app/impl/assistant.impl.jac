impl tools_of(keeper: Keeper) -> list[ByTool] {
    return [
        keeper.list_beds,
        keeper.list_plants,
        keeper.list_pairs,
        keeper.list_plantings,
        keeper.needs_water,
        keeper.ready_to_harvest,
        keeper.what_fits,
        keeper.affected,
        keeper.add_bed,
        keeper.remove_bed,
        keeper.add_plant,
        keeper.add_pair,
        keeper.plant,
        keeper.remove_planting,
        keeper.record_watering,
    ];
}

impl chat(path: str, today: date) -> int {
    if not os.environ.get("OPENAI_API_KEY", "") {
        print("plotkeeper: chat needs an OpenAI key in OPENAI_API_KEY.", file=sys.stderr);
        return 3;
    }
    keeper = open_keeper(path, today);
    tools = tools_of(keeper);
    history: list[Message] = [];
    print(
        "Plotkeeper here. Ask about your garden, or tell me what to change. Say 'bye' or press "
        "Ctrl-D to stop.",
    );
    forever {
        line = "";
        try {
            line = input("\nyou> ");
        } except (EOFError, KeyboardInterrupt) {
            print();
            break;
        }
        said = line.strip();
        if not said {
            continue;
        }
        if said.lower() in ["bye", "quit", "exit", "goodbye"] {
            print("Bye. Happy gardening.");
            break;
        }
        print("plotkeeper> ", end="", flush=True);
        last = " ";
        try {
            for event in reply(said, today.isoformat(), tools, history) {
                if event.kind == ByEventKind.TEXT and event.text {
                    print(event.text, end="", flush=True);
                    last = event.text[-1];
                } elif event.kind == ByEventKind.TOOL_CALL and not last.isspace() {
                    print(" ", end="", flush=True);
                    last = " ";
                }
            }
            print();
        } except ByError as e {
            print();
            print(f"plotkeeper: no answer from the assistant: {e}", file=sys.stderr);
        } except KeyboardInterrupt {
            print();
            print("(stopped)");
        }
    }
    return 0;
}
