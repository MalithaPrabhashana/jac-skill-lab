"""Drawing every screen with raylib shapes and text; it shows what the rules decided and decides nothing."""

import from raylib {
    BeginDrawing,
    BLACK,
    ClearBackground,
    Color,
    DrawCircle,
    DrawEllipse,
    DrawLineV,
    DrawRectangle,
    DrawText,
    EndDrawing,
    MeasureText,
    Vector2,
    WHITE,
}

glob WATERS: list[Color] = [
         Color(r=24, g=98, b=140, a=255),
         Color(r=22, g=120, b=110, a=255),
         Color(r=56, g=70, b=140, a=255),
         Color(r=90, g=50, b=110, a=255),
         Color(r=18, g=40, b=72, a=255),
     ],
     BODY: Color = Color(r=246, g=143, b=64, a=255),
     FIN: Color = Color(r=226, g=104, b=44, a=255),
     PEARL: Color = Color(r=255, g=236, b=170, a=255),
     JELLY_COLOUR: Color = Color(r=236, g=120, b=200, a=220),
     LIGHT: Color = Color(r=200, g=230, b=240, a=255),
     SHADE: Color = Color(r=0, g=0, b=0, a=120);

def draw_frame(session: Session);

def draw_title(session: Session);

def draw_end(session: Session);

def draw_table(table: list[Score], top: int);

def centre(text: str, y: int, size: int, colour: Color);

def draw_game(game: Game);

def draw_status(game: Game);

def draw_food(food: Food);

def draw_jelly(jelly: Jelly);

def draw_fish(fish: Fish);
