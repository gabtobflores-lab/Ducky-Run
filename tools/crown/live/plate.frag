/* the pieces round the great fragment in the opening, as the card's own ray tracer saw them, out of focus and all: a picture for each depth, standing where they are (tools/crown/open.js). Six tiles: how solid; what they have from the sun at four of its places; from the sky */
varying vec2 uv;uniform sampler2D o;uniform vec4 wt;uniform vec3 sc;uniform float al;
float T(float x,float y){return texture2D(o,(vec2(x,y)+clamp(uv,.004,.996))/vec2(3.,2.)).r;}
void main(){float a=max(0.,(T(0.,0.)-.02)/.98);if(a<.004){gl_FragColor=vec4(0.);return;}vec4 s=pow(vec4(T(1.,0.),T(2.,0.),T(0.,1.),T(1.,1.)),vec4(2.2))*2.4;vec3 c=(vec3(.42,.62,1.)*pow(T(2.,1.),2.2)*1.2+dot(s,wt)*sc*vec3(.70,.632,.539))/max(a,.02);
  c=c*(1.+c*.10)/(1.+c*.62);c=pow(clamp(c*1.16,0.,1.),vec3(.80));gl_FragColor=vec4(c+dith(),1.)*(a*al);}
