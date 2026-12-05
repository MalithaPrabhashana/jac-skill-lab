node Question {
    has text: str;
    has timestamp: float;
}

node Answer {
    has content: str;
}

def:protect save_question(question_text: str) -> str {
    q = root ++> Question(text=question_text, timestamp=0.0);
    q ++> Answer(content="");
    return str(q);
}

walker:protect GetQuestions {
    has results: list[dict[str, any]] = [];

    can start with Root entry {
        visit [-->][?:Question];
    }

    can each with Question entry {
        self.results.append({
            "id": str(here),
            "text": here.text,
            "answer": "",
            "timestamp": here.timestamp
        });
    }
}

walker:protect GetSingleQuestion {
    has question_id: str = "";
    has result: dict[str, any] | None = None;

    can start with Root entry {
        visit [-->][?:Question];
    }

    can each with Question entry {
        if str(here) == self.question_id {
            self.result = {
                "id": str(here),
                "text": here.text,
                "answer": "",
                "timestamp": here.timestamp
            };
        }
    }
}

walker:protect UpdateAnswer {
    has question_id: str = "";
    has answer_content: str = "";

    can start with Root entry {
        visit [-->][?:Question];
    }

    can each with Question entry {
        if str(here) == self.question_id {
            report here;
        }
    }
}

def:protect get_history -> any {
    w = GetQuestions();
    root |> w;
    return w.results;
}

def:protect get_question(question_id: str) -> any {
    w = GetSingleQuestion(question_id=question_id);
    root |> w;
    return w.result;
}

def:protect update_answer(question_id: str, content: str) -> bool {
    w = UpdateAnswer(question_id=question_id, answer_content=content);
    root |> w;
    return True;
}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}
