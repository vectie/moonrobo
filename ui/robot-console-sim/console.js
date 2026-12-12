const node = id => document.getElementById(id);
const params = new URLSearchParams(location.search);
const embedded = params.get('embed') === '1' && window.parent !== window;
if (params.get('display') === 'screen') document.body.classList.add('center-display');
let parentAppearance, frameLabel = 'Frame';
if (embedded) {
  document.body.classList.add('embedded');
  try { parentAppearance = window.parent.document.documentElement; } catch { /* another origin */ }
  const main = document.querySelector('main');
  new ResizeObserver(() => {
    window.parent.postMessage({ type: 'moonrobo:console-resize', height: main.getBoundingClientRect().height }, location.origin);
  }).observe(main);
}
const shownText = new Map();
function setText(id, value) {
  if (shownText.get(id) === value) return;
  shownText.set(id, value);
  const text = parentAppearance ? window.parent.MoonSuiteI18n?.translateText(value) ?? value : value;
  if (node(id).textContent !== text) node(id).textContent = text;
}
if (parentAppearance) {
  const syncAppearance = () => {
    document.documentElement.lang = parentAppearance.lang;
    document.documentElement.dataset.theme = parentAppearance.dataset.theme || 'dark';
    frameLabel = window.parent.MoonSuiteI18n?.translateText('Frame') ?? 'Frame';
    window.parent.MoonSuiteI18n?.translate(document.body);
  };
  const observer = new MutationObserver(syncAppearance);
  const watchAppearance = () => {
    observer.observe(parentAppearance, { attributes: true, attributeFilter: ['lang', 'data-theme'] });
    syncAppearance();
  };
  window.addEventListener('pageshow', watchAppearance);
  window.addEventListener('pagehide', () => observer.disconnect());
  watchAppearance();
}
const keys = new Set();
const controlKeys = new Set(['KeyW','KeyA','KeyS','KeyD','ArrowLeft','ArrowRight','ArrowUp','ArrowDown','Space']);
const drag = { left: [0,0], right: [0,0] };
let active = 'vectie-t1', sequence = 0, paused = false, videoFault = false, inputFault = false;
let hold = false, gripPulse = 0, lastCapture = -100, encoding = false, captureEpoch = 0, snapshot;
const now = () => Math.floor(performance.now());
const source = document.createElement('canvas'); source.width=640; source.height=480;
const display = node('video'), screen = display.getContext('2d');
const press = (id, flag) => node(id).setAttribute('aria-pressed', String(flag));
function neutralize() {
  keys.clear(); hold = false; drag.left = [0,0]; drag.right = [0,0]; gripPulse = 0;
}
function reportTarget() {
  if (embedded) window.parent.postMessage({ type: 'moonrobo:console-target', target: active }, location.origin);
}
reportTarget();
function switchTarget(target) {
  if (target === active) return;
  active=target; model.select(target); reportTarget(); snapshot = JSON.parse(model.observe(now()));
  neutralize(); screen.clearRect(0,0,640,480); lastCapture=-100;
  press('t1',target==='vectie-t1'); press('e1',target==='noetix-e1');
  node('targetName').textContent=target==='vectie-t1'?'Vectie T1':'Noetix E1';
  setText('camera', target==='vectie-t1'?'Front camera · simulated':'Neck camera · simulated');
  node('grip').hidden=target!=='vectie-t1';
}
node('t1').onclick=()=>switchTarget('vectie-t1');node('e1').onclick=()=>switchTarget('noetix-e1');
node('pause').onclick=()=>{paused=!paused;neutralize();press('pause',paused);};
node('grip').onclick=()=>{if(snapshot?.status==='Enabled') gripPulse=snapshot.t1.grip?1<<6:1<<5;};
node('dropVideo').onclick=()=>{
  videoFault=!videoFault;
  captureEpoch+=1;
  neutralize();
  press('dropVideo',videoFault);
};
node('dropInput').onclick=()=>{inputFault=!inputFault;neutralize();press('dropInput',inputFault);};
node('lateFrame').onclick=()=>{
  const other=active==='noetix-e1'?'vectie-t1':'noetix-e1';
  const accepted=model.frame(other,snapshot.generation-1,sequence+1,now(),now());
  setText('result', accepted?'Unexpected frame accepted':'Old camera frame rejected');
};
for (const key of ['left','right']) {
  const stick=node(key);
  function pointer(e) {
    const bounds=stick.getBoundingClientRect(), scale=bounds.width*0.37;
    const clamp=n=>Math.round(Math.max(-1,Math.min(1,n))*1000);
    drag[key]=[clamp((e.clientX-bounds.left-bounds.width/2)/scale),clamp((bounds.top+bounds.height/2-e.clientY)/scale)];
  }
  stick.onpointerdown=e=>{stick.setPointerCapture(e.pointerId); pointer(e);};
  stick.onpointermove=e=>{if(stick.hasPointerCapture(e.pointerId)) pointer(e);};
  for(const event of ['pointerup','pointercancel','lostpointercapture']) stick.addEventListener(event,()=>{drag[key]=[0,0];});
}
node('enable').onpointerdown=e=>{node('enable').setPointerCapture(e.pointerId);hold=true;};
for(const event of ['pointerup','pointercancel','lostpointercapture']) node('enable').addEventListener(event,()=>{hold=false;});
window.addEventListener('keydown',e=>{
  if (e.ctrlKey || e.altKey || e.metaKey) return;
  if (!controlKeys.has(e.code) || (e.code==='Space' && document.activeElement!==document.body && document.activeElement!==node('enable'))) return;
  e.preventDefault(); if(!e.repeat) keys.add(e.code);
});
window.addEventListener('keyup',e=>keys.delete(e.code));window.addEventListener('blur',neutralize);
document.addEventListener('visibilitychange',()=>{
  if (document.hidden) {
    captureEpoch+=1;
    neutralize();
  }
});
const labels={Ready:'Ready · press and hold enable',Enabled:'Enabled · simulation',ViewOnly:'View only · release and center controls',VideoLost:'Camera feed lost',InputLost:'Controller link lost',Paused:'Paused'};
function axis(pos,neg,fallback) { return keys.has(pos)||keys.has(neg) ? 1000*(Number(keys.has(pos))-Number(keys.has(neg))) : fallback; }
function capture(at, previous) {
  const target = active, generation = previous.generation, id = ++sequence;
  const epoch = captureEpoch;
  const pose = target==='vectie-t1' ? previous.t1 : previous.e1;
  encoding = true;
  lastCapture = at;
  cameraScene(source,pose,target);
  source.toBlob(async jpeg => {
    try {
      if (!jpeg) return;
      const image = await createImageBitmap(jpeg);
      if (epoch === captureEpoch && !videoFault && model.frame(target,generation,id,at,now())) screen.drawImage(image,0,0);
      image.close();
    } catch {
      // The model expires the last accepted frame if decoding fails.
    } finally { encoding = false; }
  },'image/jpeg',0.82);
}
function tick() {
  if (document.hidden) return;
  const at=now();
  const previous=JSON.parse(model.observe(at));
  if (!videoFault && !encoding && at-lastCapture>=65) capture(at,previous);
  const lx=axis('KeyD','KeyA',drag.left[0]),ly=axis('KeyW','KeyS',drag.left[1]);
  const rx=axis('ArrowRight','ArrowLeft',drag.right[0]),ry=axis('ArrowUp','ArrowDown',drag.right[1]);
  const enabled=hold||keys.has('Space');
  snapshot=JSON.parse(model.step(at,!inputFault,lx,ly,rx,ry,(enabled?1<<11:0)|(paused?1<<8:0)|gripPulse));
  const pose=active==='vectie-t1'?snapshot.t1:snapshot.e1;
  display.dataset.pose=JSON.stringify(pose);
  gripPulse=0;
  const grip = node('grip');
  grip.disabled = snapshot.status !== 'Enabled';
  setText('grip', snapshot.t1.grip?'Open T1 grip':'Close T1 grip');
  press('enable',enabled);
  node('left').firstElementChild.style.transform=`translate(${lx*0.021}px,${-ly*0.021}px)`;
  node('right').firstElementChild.style.transform=`translate(${rx*0.021}px,${-ry*0.021}px)`;
  const gate=node('gate'),label=labels[snapshot.status]??snapshot.status;
  setText('gate',label);
  gate.dataset.fault=String(['VideoLost','InputLost','Paused'].includes(snapshot.status));
  node('blank').hidden=snapshot.frame_age_ms>=0&&snapshot.frame_age_ms<500;
  setText('blank',videoFault?'Simulated camera offline':'Waiting for simulated video');
  setText('stats',node('blank').hidden?`640 × 480 · ${frameLabel} ${snapshot.frame_sequence}`:'No fresh frame');
}
snapshot=JSON.parse(model.observe(now()));tick();window.setInterval(tick,33);
