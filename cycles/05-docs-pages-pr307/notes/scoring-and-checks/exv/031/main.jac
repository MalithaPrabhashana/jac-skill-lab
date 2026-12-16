# expect: E1053
import from stdjac { By, ByCall, ByEvent }

obj Plain(By) {
    def invoke(call: ByCall) -> any {
        return call.decode("done");
    }
}

def chat(message: str) -> Iterator[ByEvent] by Plain();
