// The web's renderer hands colours to shaders as sRGB and wants them back so. Others use linear ones.
// Baked light and the sky were made to look right on the web. With these, they look the same elsewhere.

#ifndef WEB_COLOURS
#define WEB_COLOURS
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 as_web_gives(vec3 given) { return given; }
vec3 as_web_shows(vec3 wanted) { return wanted; }
#else
vec3 as_web_gives(vec3 given) { return max(1.055 * pow(given, vec3(1.0 / 2.4)) - 0.055, vec3(0.0)); }
vec3 as_web_shows(vec3 wanted) { return wanted * (wanted * (wanted * 0.3053 + 0.6822) + 0.0125); }
#endif
#endif
