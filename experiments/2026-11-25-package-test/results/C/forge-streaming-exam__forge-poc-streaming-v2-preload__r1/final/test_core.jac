import from store { Question, create_question, stream_answer, save_answer, list_questions, delete_question }

test "question creation and listing" {
    q_id: str = create_question("What is AI?");
    assert q_id != "";

    questions: list[Question] = list_questions();
    assert len(questions) == 1;
    assert questions[0].text == "What is AI?";
}

test "answer saving" {
    q_id: str = create_question("Test question");
    ok: bool = save_answer(q_id, "Test answer");
    assert ok;

    questions: list[Question] = list_questions();
    assert questions[0].answer == "Test answer";
}

test "question deletion" {
    q_id: str = create_question("Delete me");
    ok: bool = delete_question(q_id);
    assert ok;

    questions: list[Question] = list_questions();
    assert len(questions) == 0;
}
