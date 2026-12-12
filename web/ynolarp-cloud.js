'use strict';
(() => {
  const max = 2 * 1024 * 1024;
  const url = '/api/larp/save?slot=1';
  let owner = '', module, revision = null, pending = null, flight = null, conflict = false, started = false, note = 'Preparing saves…', lastSaved = '', error = false, applying = false;
  const key = () => 'ynolarp.pending.v1.' + owner;
  const valid = b => b instanceof Uint8Array && b.length <= max && b.length > 12 && b[0] === 11 && new TextDecoder().decode(b.slice(1,12)) === 'LcfSaveData';
  const emit = (msg, failed=false) => {note = msg; error=failed; console.info('[Save Data]', msg);};
  function encode(b) {let s=''; for(let i=0;i<b.length;i+=8192)s+=String.fromCharCode(...b.subarray(i,i+8192));return btoa(s);}
  function persist() {if(!owner)return;try {if(pending)localStorage.setItem(key(),JSON.stringify({data:encode(pending),base:revision}));else localStorage.removeItem(key());} catch(e) {console.warn('Pending save could not be cached',e);}}
  function headers() {return {'X-YNOLarp-Account':owner};}
  async function remote() {
    const r=await fetch(url,{headers:headers(),cache:'no-store'});
    if(r.status===404)return {bytes:null,tag:null};
    if(!r.ok)throw Error('Cloud save unavailable ('+r.status+'). Reload and sign in again if needed.');
    const bytes=new Uint8Array(await r.arrayBuffer()), tag=r.headers.get('ETag');
    if(!valid(bytes)||!tag)throw Error('Invalid cloud save or missing server update.');
    return {bytes,tag};
  }
  async function prepare() {
    const r=await fetch('/api/info',{cache:'no-store'});
    if(!r.ok)throw Error('Could not verify account. Reload to try again.');
    const p=await r.json();
    if(!p.registered){emit('Guest: saves stay on this device.');return {path:'Save-guest-v2',data:null};}
    if(!/^[A-Za-z0-9]{16}$/.test(p.uuid))throw Error('Invalid account identity');
    owner=p.uuid;
    const cloud=await remote(); revision=cloud.tag;
    try {const raw=localStorage.getItem(key());if(raw){const rec=JSON.parse(raw);const bytes=Uint8Array.from(atob(rec.data),c=>c.charCodeAt(0));if(valid(bytes)&&(rec.base===null||typeof rec.base==='string')){pending=bytes;revision=rec.base;}}}catch(e){console.warn('Could not read pending save',e);}
    emit(pending?'Local save pending sync.':cloud.bytes?'Cloud save loaded.':'No cloud save yet. Save in the game to begin.');
    return {path:'Save-'+owner,data:pending||cloud.bytes};
  }
  function capture(slot) {
    if(!module)throw Error('Game is not ready');
    let bytes=null;const api=module.api_private, old=api.download_js;
    api.download_js=(ptr,size)=>{if(size>0&&size<=max)bytes=module.HEAPU8.slice(ptr,ptr+size);};
    try {if(!module.api.downloadSavegame(slot))return null;} finally {api.download_js=old;}
    if(!valid(bytes))throw Error('Invalid save data');return bytes;
  }
  function apply(bytes,refresh=false) {
    if(!module||!valid(bytes))throw Error('Game is not ready or invalid .lsd file');
    const ptr=module._malloc(bytes.length);if(!ptr)throw Error('Not enough memory');
    applying=true;try {module.HEAPU8.set(bytes,ptr);if(!module.api_private.uploadSavegameStep2(1,ptr,bytes.length))throw Error('The game rejected this save.');}finally{applying=false;module._free(ptr);}
    if(refresh)module.api.refreshScene();
  }
  async function drain() {
    if(!owner||!pending||conflict)return;
    if(flight)return flight;
    flight=(async()=>{
      while(pending&&!conflict){
        const bytes=pending, base=revision;
        emit('Saving to account…');
        try {
          const h=headers();h[base===null?'If-None-Match':'If-Match']=base===null?'*':base;
          const r=await fetch(url,{method:'PUT',headers:h,body:bytes});
          if(r.status===412){conflict=true;emit('Another session changed the cloud save. Export your local save before replacing it.');return;}
          if(!r.ok)throw Error('Sync failed ('+r.status+'). Retry from Save Data.');
          const tag=r.headers.get('ETag');if(!tag)throw Error('Missing save confirmation.');
          revision=tag;lastSaved=new Date().toLocaleString();if(pending===bytes)pending=null;persist();
          emit('Saved to account · '+lastSaved);
        }catch(e){emit(e.message+' Local save retained.',true);return;}
      }
    })();
    try {await flight;}finally{flight=null;}
  }
  function queue(bytes){if(!owner){emit('Saved on this device.');return;}pending=bytes;persist();void drain();}
  function attach(m){module=m;started=true;window.onSaveSlotUpdated=slot=>{if(applying)return;try{const bytes=capture(Number(slot));if(!bytes)return;if(Number(slot)!==1)apply(bytes);queue(bytes);}catch(e){emit('Save could not be uploaded: '+e.message,true);}};if(pending)void drain();}
  function exportFile(){const bytes=pending||capture(1);if(!bytes)throw Error('File 1 is empty.');const link=document.createElement('a');const u=URL.createObjectURL(new Blob([bytes]));link.href=u;link.download='Save01.lsd';document.body.append(link);link.click();link.remove();setTimeout(()=>URL.revokeObjectURL(u),30000);}
  async function importFile(file){if(!started)throw Error('Game is not ready.');if(!file||file.size>max||!file.name.toLowerCase().endsWith('.lsd'))throw Error('Choose a .lsd file up to 2 MiB.');if(flight)await flight;if(conflict)throw Error('Resolve the cloud conflict before importing.');const bytes=new Uint8Array(await file.arrayBuffer());apply(bytes,true);queue(bytes);if(flight)await flight;}
  async function replaceCloud(){if(!conflict||!pending)return;const latest=await remote();revision=latest.tag;conflict=false;persist();await drain();}
  window.ynolarpCloud={prepare,attach,exportFile,importFile,replaceCloud,retry:drain,hasSave:()=>!!(pending||capture(1)),status:()=>({started,owner,note,pending:!!pending,conflict,error,saving:!!flight,confirmed:revision!==null})};
  window.addEventListener('online',()=>void drain());
})();
