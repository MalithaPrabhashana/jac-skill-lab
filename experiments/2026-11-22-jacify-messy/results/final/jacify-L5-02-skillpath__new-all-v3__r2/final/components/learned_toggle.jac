import from catalog { set_learned }

def:pub LearnedToggle(topicId: str, learned: bool, onChanged: Callable[[], None]) -> JsxElement {
    async def toggle {
        await set_learned(topicId, not learned);
        onChanged();
    }

    <>
        <p>{"Status: " + ("learned" if learned else "not learned")}</p>
        <button onClick={lambda { toggle(); }}>{"Mark not learned" if learned else "Mark learned"}</button>
    </>
}
