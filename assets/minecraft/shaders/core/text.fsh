#version 330
// SK_DIALOG_UNLIT_26_2: camera-adjacent fullbright text only.

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#moj_import <minecraft:fog.glsl>
#endif

#moj_import <minecraft:dynamictransforms.glsl>

uniform sampler2D Sampler0;

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
in float sphericalVertexDistance;
in float cylindricalVertexDistance;
#endif

in vec4 vertexColor;
in vec2 texCoord0;
flat in float skDialogUnlit;
flat in float rpgSkillShade;
in vec2 rpgSkillUV;

out vec4 fragColor;

void main() {
#ifdef IS_GRAYSCALE
    vec4 texColor = texture(Sampler0, texCoord0).rrrr;
#else
    vec4 texColor = texture(Sampler0, texCoord0);
#endif

    // Reveal top to bottom, leaving a shrinking dark strip along the bottom.
    if (rpgSkillShade > 0.0 && rpgSkillUV.y >= 1.0 - rpgSkillShade) {
        texColor.rgb *= 0.28;
    }

    // Keep glyph texture colour and animation alpha. Never change depth,
    // position, blending or the selected/unselected option colours.
    if (skDialogUnlit > 0.5) {
        vec4 uiColor = texColor * vertexColor;
        if (uiColor.a < 0.1) discard;
        fragColor = uiColor;
        return;
    }

#ifdef IS_SEE_THROUGH
    vec4 color = texColor * vertexColor;
#else
    vec4 color = texColor * vertexColor * ColorModulator;
#endif
    if (color.a < 0.1) {
        discard;
    }

#ifdef IS_SEE_THROUGH
    fragColor = color * ColorModulator;
#elif defined(IS_GUI)
    fragColor = color;
#else
    fragColor = apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);
#endif
}
