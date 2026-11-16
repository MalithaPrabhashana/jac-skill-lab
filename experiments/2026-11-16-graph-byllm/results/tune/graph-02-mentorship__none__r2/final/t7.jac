def outer(adj: dict[str, list[str]], start: str) -> dict[str, int] {
    memo: dict[str, dict[str, bool]] = {};

    def desc(name: str) -> dict[str, bool] {
        if name in memo {
            return memo[name];
        }
        result: dict[str, bool] = {};
        for child in adj[name] {
            result[child] = True;
            for d in desc(child) {
                result[d] = True;
            }
        }
        memo[name] = result;
        return result;
    }

    counts: dict[str, int] = {};
    for name in adj {
        counts[name] = len(desc(name));
    }
    return counts;
}

with entry {
    adj = {"Ann": ["Ben", "Cal"], "Ben": ["Dan"], "Cal": ["Dan"], "Dan": []};
    print(outer(adj, "Ann"));
}
