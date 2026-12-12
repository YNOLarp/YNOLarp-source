'use strict';
(() => {
 const $ = id => document.getElementById(id);
 let signedIn=false,busy=false;
 const result=(id,message)=>{$(id).textContent=message;};
 document.querySelectorAll('[data-larp-close]').forEach(button=>button.addEventListener('click',()=>$(button.dataset.larpClose).close()));
 function cloud(){const c=$('game').contentWindow.ynolarpCloud;if(!c||!c.status().started)throw Error('Game is not ready yet');return c;}
 async function getProfile(){try{const r=await fetch('/api/info',{cache:'no-store'});if(!r.ok)throw Error();const p=await r.json();signedIn=!!p.registered;$('larpIdentity').textContent=signedIn?p.name:'Guest';$('larpAccountButton').textContent=signedIn?'Log Out':'Log In';}catch{$('larpIdentity').textContent='Offline';}}
 async function auth(action){if(busy)return;if(action!=='logout'&&!$('larpAuthForm').reportValidity())return;busy=true;$('larpLogin').disabled=$('larpRegister').disabled=$('larpAccountButton').disabled=true;try{const body=action==='logout'?{}:{username:$('larpUser').value.trim(),password:$('larpPass').value};const r=await fetch('/api/larp/'+action,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(body)});const data=await r.json();if(!r.ok)throw Error(data.message||'Request failed');$('larpPass').value='';location.reload();}catch(e){if(action==='logout')alert(e.message);else result('larpAuthResult',e.message);}finally{busy=false;$('larpLogin').disabled=$('larpRegister').disabled=$('larpAccountButton').disabled=false;}}
 $('larpAccountButton').addEventListener('click',async()=>{if(signedIn){try{const c=cloud();await c.retry();if(c.status().pending){alert('Your save has not synced. Open Save Data to retry or export it before signing out.');return;}}catch(e){console.warn(e);}if(confirm('Sign out and reload the game? Save your progress first.'))auth('logout');}else{result('larpAuthResult','');$('larpAccount').showModal();}});
 $('larpAuthForm').addEventListener('submit',e=>{e.preventDefault();auth('login');});$('larpRegister').addEventListener('click',()=>auth('register'));
 function update(){
  if (!$('larpSaves').open) return;
  try {
   const c=cloud(), s=c.status(), hasSave=c.hasSave();
   $('larpSyncStatus').textContent=hasSave?'Saved':'Empty';
   $('larpImport').disabled=false;
   $('larpExport').disabled=!hasSave;
   const warning=$('larpSaveWarning');
   warning.hidden=!s.conflict&&!s.pending&&!s.error;
   warning.textContent=warning.hidden?'':s.note;
   $('larpRetry').hidden=!s.pending||s.conflict;
   $('larpReplace').hidden=!s.conflict;
   $('larpSaveRecovery').hidden=!s.pending&&!s.conflict;
   if(s.pending) $('larpSyncStatus').textContent=s.saving?'Saving…':'Saved locally';
   else if(s.error) $('larpSyncStatus').textContent=hasSave?'Saved locally':'Unavailable';
   else if(hasSave&&s.owner&&!s.confirmed) $('larpSyncStatus').textContent='Saved locally';
  } catch(e) {
   $('larpSyncStatus').textContent='Loading…';
   $('larpImport').disabled=$('larpExport').disabled=true;
  }
 }
 $('larpSaveButton').addEventListener('click',()=>{result('larpSaveResult','');$('larpSaves').showModal();update();});
 $('larpImport').addEventListener('click',()=>{if(confirm('Return to the game title screen first. Import replaces File 1 and your account save. Continue?')){$('larpFile').value='';$('larpFile').click();}});
 $('larpFile').addEventListener('change',async()=>{try{const f=$('larpFile').files[0];if(!f)return;const c=cloud();await c.importFile(f);result('larpSaveResult',c.status().pending?'Imported locally. Account save not yet confirmed.':'Imported into File 1. Select it in Dream Diary.');}catch(e){result('larpSaveResult',e.message);}update();});
 $('larpExport').addEventListener('click',()=>{try{cloud().exportFile();result('larpSaveResult','Export requested.');}catch(e){result('larpSaveResult',e.message);}});
 $('larpRetry').addEventListener('click',async()=>{try{await cloud().retry();}catch(e){result('larpSaveResult',e.message);}update();});
 $('larpReplace').addEventListener('click',async()=>{if(!confirm('Replace the newer cloud save with the local pending save? Export first if needed.'))return;try{await cloud().replaceCloud();}catch(e){result('larpSaveResult',e.message);}update();});
 window.addEventListener('beforeunload',e=>{try{if(cloud().status().pending){e.preventDefault();e.returnValue='';}}catch{}});
 getProfile();update();setInterval(update,500);
})();
