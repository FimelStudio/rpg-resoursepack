#version 330
// SK_DIALOG_UNLIT_26_2: reserved 15/14 dialogue text, independent of camera distance.

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:sample_lightmap.glsl>
#endif

#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>

in vec3 Position;
in vec4 Color;
in vec2 UV0;
#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
in ivec2 UV2;
#endif

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
uniform sampler2D Sampler2;
out float sphericalVertexDistance;
out float cylindricalVertexDistance;
#endif

out vec4 vertexColor;
out vec2 texCoord0;
flat out float skDialogUnlit;

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
    skDialogUnlit = 0.0;

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
        // Only explicitly marked non-option dialogue text uses this correction.
    // Options keep their original 15/15 light channels and vanilla rendering.
    bool dialogueUi = UV2.x == 240 && UV2.y == 224;
    skDialogUnlit = dialogueUi ? 1.0 : 0.0;
    vertexColor = dialogueUi ? Color : Color * sample_lightmap(Sampler2, UV2);
#else
    vertexColor = Color;
#endif

#if defined(IS_GUI)
    // BetterTitle-inspired screen anchoring, isolated to the RPG HUD marker colors.
    int hudSlot = int(round(Color.g * 255.0));
    bool rpgHud = abs(Color.r - 254.0 / 255.0) < 0.001 && abs(Color.b - 1.0 / 255.0) < 0.001 && hudSlot >= 1 && hudSlot <= 27;
    if (rpgHud) {
        int cornerId = gl_VertexID % 4;
        vec2 corner = vec2(cornerId >= 2 ? 1.0 : 0.0, cornerId == 1 || cornerId == 2 ? 1.0 : 0.0);
        vec2 size = hudSlot <= 2 ? vec2(90.0, 9.0) : vec2(5.0, 7.0);
        vec2 offset = vec2(-91.0, hudSlot == 2 ? -48.0 : -39.0);
        if (hudSlot >= 3 && hudSlot <= 11) offset = vec2(-72.0 + float(hudSlot - 3) * 5.0, -38.0);
        if (hudSlot >= 12 && hudSlot <= 13) offset = vec2(-68.0 + float(hudSlot - 12) * 5.0, -47.0);
        if (hudSlot >= 14 && hudSlot <= 17) offset = vec2(-24.0 + float(hudSlot - 14) * 5.0, -38.0);
        if (hudSlot == 18) { size = vec2(182.0, 7.0); offset = vec2(-91.0, -30.0); }
        if (hudSlot >= 19) offset = vec2(-23.0 + float(hudSlot - 19) * 5.0, -30.0);
        vec2 guiPixel = vec2(ProjMat[0][0], -ProjMat[1][1]);
        vec2 screen = 2.0 / guiPixel;
        vec2 pixel = vec2(screen.x * 0.5, screen.y) + offset + corner * size;
        gl_Position.xy = vec2(pixel.x * guiPixel.x - 1.0, 1.0 - pixel.y * guiPixel.y) * gl_Position.w;
        vertexColor = hudSlot >= 14 && hudSlot <= 17 ? vec4(1.0, 0.82, 0.28, Color.a) : vec4(1.0, 1.0, 1.0, Color.a);
        if (hudSlot >= 19) vertexColor.rgb = mix(vec3(0.70,0.94,1.0), vec3(0.95,0.72,1.0), clamp(float(hudSlot-19)/8.0,0.0,1.0));
    }
#endif
    texCoord0 = UV0;
}
