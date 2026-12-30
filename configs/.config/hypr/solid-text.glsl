// A window whose background is see-through and whose content is not: text, icons and pictures.
// The Hypr-DarkWindow plugin puts this into Hyprland's own shader for windows: see tweaks.lua.
//
// `alpha` is Hyprland's: the opacity of the window, by which it multiplies the colour after
// this. It is divided out here for everything that differs enough from the background.

uniform vec3  background;   // the theme's
uniform float least;        // windows get no more see-through than this, unless they fade in or out

// How far a colour is from the background, in its red, green or blue, from 0 to 1. Up to `NEAR`
// it counts as background, such as that of cards and sidebars, and from `FAR` on as content.
const float NEAR = 0.16;
const float FAR  = 0.40;

void windowShader(inout vec4 color) {
    if (color.a <= 0.0 || alpha <= 0.0)
        return;

    vec3  own     = color.rgb / color.a;
    vec3  away    = abs(own - background);
    float content = smoothstep(NEAR, FAR, max(away.r, max(away.g, away.b)));

    float fade    = min(1.0, alpha / least);                // all of it fades, content too
    float opacity = mix(alpha / fade, 1.0, content);

    // Only the background is let through, so what is drawn on it stands out as much as before.
    vec3 shown = clamp(own - (1.0 - opacity) * background, 0.0, opacity);
    color      = vec4(shown, opacity) * color.a * fade / alpha;
}
