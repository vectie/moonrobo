// Kinematic first-person fixture. The camera moves through fixed world geometry.
function cameraScene(canvas, pose, profile) {
  const ctx = canvas.getContext('2d');
  const t1 = profile === 'vectie-t1';
  const x = pose.x_mm / 1000, z = pose.y_mm / 1000;
  const eye = t1 ? 1.29 : 1.51;
  const yaw = (pose.yaw_deg + pose.pan_deg) * Math.PI / 180;
  const pitch = pose.tilt_deg * Math.PI / 180;
  const sy = Math.sin(yaw), cy = Math.cos(yaw), sp = Math.sin(pitch), cp = Math.cos(pitch);
  const w = canvas.width, h = canvas.height, focal = w * 0.77;
  const sky = ctx.createLinearGradient(0, 0, 0, h);
  sky.addColorStop(0, '#1d303c'); sky.addColorStop(1, '#687b78');
  ctx.fillStyle = sky; ctx.fillRect(0, 0, w, h);
  const faces = [];
  function camera([a,b,c]) {
    const u = a-x, v = b-eye, d = c-z;
    const back = cy*d + sy*u;
    return [cy*u - sy*d, cp*v - sp*back, sp*v + cp*back];
  }
  function face(points, color) {
    const pts = points.map(camera), clip = [], near = 0.10;
    for (let i=0; i<pts.length; i++) {
      const a=pts[i], b=pts[(i+1)%pts.length];
      if (a[2]>=near) clip.push(a);
      if ((a[2]>=near)!==(b[2]>=near)) {
        const t=(near-a[2])/(b[2]-a[2]);
        clip.push([a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,near]);
      }
    }
    if (clip.length<3) return;
    faces.push({depth:clip.reduce((sum,p)=>sum+p[2],0)/clip.length,color,
      points:clip.map(([u,v,d])=>[w/2+focal*u/d,h/2-focal*v/d])});
  }
  function rect(x0,z0,x1,z1,y,color) { face([[x0,y,z0],[x1,y,z0],[x1,y,z1],[x0,y,z1]],color); }
  function box(x0,y0,z0,x1,y1,z1,palette) {
    face([[x0,y0,z0],[x1,y0,z0],[x1,y1,z0],[x0,y1,z0]],palette[0]);
    face([[x0,y0,z0],[x0,y0,z1],[x0,y1,z1],[x0,y1,z0]],palette[1]);
    face([[x1,y0,z0],[x1,y0,z1],[x1,y1,z1],[x1,y1,z0]],palette[2]);
    rect(x0,z0,x1,z1,y1,palette[3]);
  }
  const steel=['#405760','#344750','#536675','#78908d'];
  const boxColor=t1 ? ['#b37841','#785635','#936843','#c19556'] : ['#598788','#426b70','#36636a','#72a09b'];
  for (let j=-2;j<12;j++) for(let i=-5;i<5;i++) rect(i,j,i+1,j+1,0,(i+j)%2===0?'#707879':'#666f71');
  for (let j=-1;j<11;j++) {
    rect(-1.35,j,-1.29,j+0.57,0.008,'#d6b276');
    rect(1.29,j,1.35,j+0.57,0.008,'#d6b276');
  }
  face([[-5,0,11],[5,0,11],[5,4,11],[-5,4,11]],'#53696b');
  face([[-5,0,-2],[-5,0,11],[-5,4,11],[-5,4,-2]],'#475c62');
  face([[5,0,-2],[5,0,11],[5,4,11],[5,4,-2]],'#628083');
  box(-1.0,0,9.1,1.0,2.8,9.25,['#283e47','#32474e','#354f55','#638283']);
  for (let j=3.3;j<9;j+=2.15) {
    box(-3.8,0,j,-2.2,0.72,j+1.15,steel);
    box(2.12,0,j+0.4,3.55,0.88,j+1.56,steel);
    box(-3.45,0.72,j+0.14,-2.63,1.46,j+0.89,boxColor);
    box(2.45,0.88,j+0.55,3.27,1.49,j+1.32,boxColor);
  }
  box(t1?-0.78:0.65,0,3.8,t1?-0.30:1.07,0.44,4.21,boxColor);
  faces.sort((a,b)=>b.depth-a.depth);
  for (const f of faces) {
    ctx.beginPath(); ctx.moveTo(...f.points[0]);
    for (const p of f.points.slice(1)) ctx.lineTo(...p);
    ctx.closePath(); ctx.fillStyle=f.color; ctx.fill();
    ctx.strokeStyle='#1b2b2f45'; ctx.lineWidth=1; ctx.stroke();
  }
  ctx.strokeStyle='#f6f4d5b3'; ctx.lineWidth=1;
  ctx.beginPath();ctx.moveTo(w/2-13,h/2);ctx.lineTo(w/2-4,h/2);ctx.moveTo(w/2+4,h/2);ctx.lineTo(w/2+13,h/2);
  ctx.moveTo(w/2,h/2-13);ctx.lineTo(w/2,h/2-4);ctx.moveTo(w/2,h/2+4);ctx.lineTo(w/2,h/2+13);ctx.stroke();
}
