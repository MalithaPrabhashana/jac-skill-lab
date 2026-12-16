obj Reviewer {
    has repo: str;

    def read_file(path: str) -> str {
        return f"{self.repo}/{path}";
    }

    def review(path: str) -> str by llm(tools=[self.read_file]);
}

sem Reviewer.review = "Review one file of the repository.";
