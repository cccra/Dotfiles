// solid-text.glsl for windows that show a chessboard in the colours of the theme, such as
// Lichess: its squares are see-through and its pieces are not, whatever their colours. All else
// is as there. tweaks.lua uses this one for those windows only.

uniform vec3  background;   // the theme's
uniform float least;        // windows get no more see-through than this, unless they fade in or out

uniform vec3 piece1;        // the darkest and lightest of the white pieces, and of the black ones,
uniform vec3 piece2;        // which have all colours in between
uniform vec3 piece3;
uniform vec3 piece4;
uniform vec3 square1;       // light and dark, and both after a move
uniform vec3 square2;
uniform vec3 square3;
uniform vec3 square4;

const float NEAR = 0.16;    // as in solid-text.glsl
const float FAR  = 0.40;

// The largest difference of two colours in red, green or blue, in steps of 255.
float apart(vec3 a, vec3 b) {
    vec3 by = abs(a - b) * 255.0;
    return max(by.r, max(by.g, by.b));
}

// How far along the way from one colour to another this one is, from 0 to 1.
float along(vec3 a, vec3 from, vec3 to) {
    return clamp(dot(a - from, to - from) / dot(to - from, to - from), 0.0, 1.0);
}

// These allow for rounding, and more for squares after a move, which Zen can draw darker.
bool is_square(vec3 a) {
    return min(apart(a, square1), apart(a, square2)) < 3.5 || min(apart(a, square3), apart(a, square4)) < 10.5;
}

bool is_piece(vec3 a) {
    return apart(a, mix(piece1, piece2, along(a, piece1, piece2))) < 2.5
        || apart(a, mix(piece3, piece4, along(a, piece3, piece4))) < 2.5;
}

vec3 beside(vec2 pixels) {
    vec4 other = x_TextureOffset(pixels);
    return other.a > 0.0 ? other.rgb / other.a : other.rgb;
}

// The smooth edge of a piece is a blend of its outline, the darkest of it, and the square right
// beside it. How much of it is piece, so that it does not show as a light line round it. -1 for
// what is not on such an edge.
float edge(vec3 own) {
    vec3 square = vec3(-1.0), outline = vec3(2.0);
    for (int x = -2; x <= 2; x++)
        for (int y = -2; y <= 2; y++) {
            if (abs(x) + abs(y) > 2 || (x == 0 && y == 0))
                continue;
            vec3 other = beside(vec2(x, y));
            if (is_square(other)) {
                if (max(abs(x), abs(y)) == 1) square = other;
            } else if (is_piece(other) && other.g < outline.g)
                outline = other;
        }
    if (square.r < 0.0 || outline.r > 1.0)
        return -1.0;

    float part = along(own, square, outline);
    return apart(own, mix(square, outline, part)) < 15.0 ? part : -1.0;
}

void windowShader(inout vec4 color) {
    if (color.a <= 0.0 || alpha <= 0.0)
        return;

    vec3  own     = color.rgb / color.a;
    vec3  away    = abs(own - background);
    float content = smoothstep(NEAR, FAR, max(away.r, max(away.g, away.b)));

    float piece = is_square(own) ? 0.0 : edge(own);
    if (piece >= 0.0)
        content = piece;
    else if (is_piece(own))
        content = 1.0;

    float fade    = min(1.0, alpha / least);
    float opacity = mix(alpha / fade, 1.0, content);

    vec3 shown = clamp(own - (1.0 - opacity) * background, 0.0, opacity);
    color      = vec4(shown, opacity) * color.a * fade / alpha;
}
