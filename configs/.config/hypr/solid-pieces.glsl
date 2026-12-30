// solid-text.glsl for windows that show a chessboard in the colours of the theme, such as
// Lichess: its squares are see-through and its pieces are not, whatever their colours. All else
// is as there. tweaks.lua uses this one for those windows only.

uniform vec3  background;   // the theme's
uniform float least;        // windows get no more see-through than this, unless they fade in or out

uniform vec3 piece1;        // white and black
uniform vec3 piece2;
uniform vec3 square1;       // light and dark, and both after a move
uniform vec3 square2;
uniform vec3 square3;
uniform vec3 square4;

const float NEAR = 0.16;    // as in solid-text.glsl
const float FAR  = 0.40;

// Whether two colours are the same, but for rounding.
bool same(vec3 a, vec3 b) {
    return all(lessThan(abs(a - b), vec3(3.5 / 255.0)));
}

bool is_square(vec3 a) {
    return same(a, square1) || same(a, square2) || same(a, square3) || same(a, square4);
}

vec3 beside(vec2 pixels) {
    vec4 other = x_TextureOffset(pixels);
    return other.a > 0.0 ? other.rgb / other.a : other.rgb;
}

// The smooth edge of a piece is a blend of its colour and that of the square. How much of it is
// piece, so that it does not show as a solid line round it. -1 for what is not on such an edge.
float edge(vec3 own) {
    vec3 square = vec3(-1.0);
    bool one = false, two = false;
    for (int x = -2; x <= 2; x++)
        for (int y = -2; y <= 2; y++) {
            if (abs(x) + abs(y) > 2 || (x == 0 && y == 0))
                continue;
            vec3 other = beside(vec2(x, y));
            if (is_square(other)) square = other;
            one = one || same(other, piece1);
            two = two || same(other, piece2);
        }
    if (square.r < 0.0)
        return -1.0;

    float part = -1.0, off = 0.06;
    for (int i = 0; i < 2; i++) {
        if (i == 0 ? !one : !two)
            continue;
        vec3  way  = (i == 0 ? piece1 : piece2) - square;
        float here = clamp(dot(own - square, way) / dot(way, way), 0.0, 1.0);
        float miss = distance(own, square + here * way);
        if (miss < off) { off = miss; part = here; }
    }
    return part;
}

void windowShader(inout vec4 color) {
    if (color.a <= 0.0 || alpha <= 0.0)
        return;

    vec3  own     = color.rgb / color.a;
    vec3  away    = abs(own - background);
    float content = smoothstep(NEAR, FAR, max(away.r, max(away.g, away.b)));

    if (same(own, piece1) || same(own, piece2))
        content = 1.0;
    else if (is_square(own))
        content = 0.0;
    else {
        float part = edge(own);
        if (part >= 0.0)
            content = part;
    }

    float fade    = min(1.0, alpha / least);
    float opacity = mix(alpha / fade, 1.0, content);

    vec3 shown = clamp(own - (1.0 - opacity) * background, 0.0, opacity);
    color      = vec4(shown, opacity) * color.a * fade / alpha;
}
