#version 330

// 与原版一致，启动阶段不依赖资源包中的包含文件。
layout(std140) uniform DynamicTransforms {
    mat4 ModelViewMat;
    vec4 ColorModulator;
    vec3 ModelOffset;
    mat4 TextureMat;
};

uniform sampler2D Sampler0;

in vec2 texCoord0;
in vec4 vertexColor;
flat in float bloodPoolOverlay;

out vec4 fragColor;

void main() {
    vec4 sampled = texture(Sampler0, texCoord0);
    // 血池覆盖将透明度存为 0～24，低于第三人称火焰的原生裁切阈值。
    // 只有上面识别出的第一人称覆盖恢复透明度；其他绘制保持原版结果。
    if (bloodPoolOverlay > 0.5 && sampled.a <= 24.5 / 255.0) {
        sampled.a = min(sampled.a * (255.0 / 24.0), 1.0);
    }
    vec4 color = sampled * vertexColor;
    if (color.a == 0.0) {
        discard;
    }
    fragColor = color * ColorModulator;
}
