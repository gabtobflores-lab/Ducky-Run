precision highp float;attribute vec4 a;attribute vec2 b;varying vec2 uv;void main(){uv=b;gl_Position=vec4(a.xy*a.w,0.,a.w);}
