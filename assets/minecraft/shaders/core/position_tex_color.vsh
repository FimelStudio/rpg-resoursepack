#version 330

// 启动阶段也会使用本着色器，因此保留原版的独立矩阵定义。
layout(std140) uniform DynamicTransforms {
    mat4 ModelViewMat;
    vec4 ColorModulator;
    vec3 ModelOffset;
    mat4 TextureMat;
};
layout(std140) uniform Projection {
    mat4 ProjMat;
};

in vec3 Position;
in vec2 UV0;
in vec4 Color;

uniform sampler2D Sampler0;

out vec2 texCoord0;
out vec4 vertexColor;
flat out float bloodPoolOverlay;

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
    texCoord0 = UV0;
    vertexColor = Color;

    // 26.2 的屏幕着火覆盖固定使用这两块斜面与顶点颜色。
    // 同时核对八个顶点，避免改变界面、水下覆盖和普通世界几何。
    bool fireColor = all(lessThan(abs(Color - vec4(1.0, 1.0, 1.0, 229.0 / 255.0)), vec4(0.00001)));
    bool fireHeight = abs(Position.y + 0.8) < 0.00002 || abs(Position.y - 0.2) < 0.00002;
    bool fireNear = abs(abs(Position.x) - 0.16557979) < 0.00002 && abs(Position.z + 0.57922797) < 0.00002;
    bool fireFar = abs(abs(Position.x) - 0.81922797) < 0.00002 && abs(Position.z + 0.40557979) < 0.00002;
    bloodPoolOverlay = fireColor && fireHeight && (fireNear || fireFar) ? 1.0 : 0.0;
    if (bloodPoolOverlay > 0.5) {
        // 原生火焰几何会把新贴图的血液下半部裁出屏幕。
        // 仅把本覆盖映射到屏幕下半区，原贴图仍是每帧十六像素。
        float vertical = clamp(Position.y + 0.8, 0.0, 1.0);
        gl_Position.y = (vertical - 1.0) * gl_Position.w;
        // 略过主要位于上方七行的透明留白，以原像素裁取可见液面。
        if (fireHeight && Position.y > 0.0) {
            texCoord0.y += 7.0 / float(textureSize(Sampler0, 0).y);
        }
    }
}
