import from jaclang.byllm.lib { MockLLM, MockToolCall }
import ai;
import from ai { Fit, job_fit, ask, search_people }
import from store { PersonSummary, add_person }
import from openings { JobSummary, add_job }

def unwrap_person(p: PersonSummary | None) -> PersonSummary {
    assert p is not None;
    return p;
}

def unwrap_job(j: JobSummary | None) -> JobSummary {
    assert j is not None;
    return j;
}

test "job_fit returns none for unknown job or person" {
    ai.fit_llm = MockLLM(outputs=[Fit(score=80, reasons=["Demo reason."])]);
    p = unwrap_person(add_person("Kay", "", []));
    j = unwrap_job(add_job("Role", "Co", "desc"));
    assert job_fit("nope", p.id) is None;
    assert job_fit(j.id, "nope") is None;
}

test "job_fit calls the model and returns its Fit" {
    ai.fit_llm = MockLLM(outputs=[Fit(score=91, reasons=["Great match."])]);
    p = unwrap_person(add_person("Leo", "Engineer", ["python"]));
    j = unwrap_job(add_job("Dev", "Co", "Build things"));
    fit = job_fit(j.id, p.id);
    assert fit is not None;
    assert fit.score == 91;
    assert fit.reasons == ["Great match."];
}

test "search_people finds by skill ignoring case" {
    add_person("Mona", "", ["python", "sql"]);
    add_person("Nina", "", ["go"]);
    found = search_people("PYTHON");
    assert found == ["Mona"];
}

test "ask answers and can use search_people tool" {
    ai.ask_llm = MockLLM(outputs=["A demo answer."]);
    answer = ask("Who knows python?");
    assert answer == "A demo answer.";
}

test "ask can call search_people as a tool" {
    ai.ask_llm = MockLLM(outputs=[
        MockToolCall(tool=search_people, args={"skill": "python"}),
        "Mona knows python."
    ]);
    answer = ask("Who knows python?");
    assert answer == "Mona knows python.";
}
