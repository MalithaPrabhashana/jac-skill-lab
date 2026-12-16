import from stdjac { By, ByCall, ByError }

obj Reading {
    has shop: str,
        total: float;
}

def read(text: str) -> Reading by reader;

sem read = "Read a till receipt's text.";

glob reader: dyn By = llm(max_output_retries=2);

"""Answers each call with the same reply, or fails as the model's API would."""
obj Fixed(By) {
    has reply: dict[str, any] = {},
        asked: int = 0;

    def invoke(call: ByCall) -> any {
        self.asked += 1;
        if not self.reply {
            raise ByError("the model's API can't be reached: Connection refused");
        }
        return call.decode(self.reply);
    }
}

test "the reply is decoded as a Reading" {
    fixed = Fixed(reply={"shop": "Corner Shop", "total": 4.5});
    reader = fixed;
    assert read("CORNER SHOP 4.50").total == 4.5;
    assert fixed.asked == 1;
}

test "a failure reaches the caller as ByError" {
    reader = Fixed();
    try {
        read("?");
        assert False, "no ByError";
    } except ByError as e {
        assert "can't be reached" in str(e);
    }
}
