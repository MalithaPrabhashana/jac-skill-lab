# expect: E2018 x2, E2198
import from os { getcwd }

obj Doc {
    has title: str = "";
}

sem Doc.heading = "Doc declares no field or method of this name.";
sem Article.title = "Nothing here is named Article.";
sem getcwd = "Declared in another module.";
