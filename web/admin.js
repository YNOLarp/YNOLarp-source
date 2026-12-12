'use strict';
const $=id=>document.getElementById(id);
let page=0, query='', busy=false;
const status=t=>{$('status').textContent=t;};
async function request(path,options={}){
 const res=await fetch('/api/larp/admin/'+path,{cache:'no-store',credentials:'same-origin',...options});
 let data;try{data=await res.json();}catch{throw Error('Server response unavailable');}
 if(!res.ok){const e=Error(data.message||'Request failed');e.status=res.status;throw e;}return data;
}
function cell(row,text){const td=row.insertCell();td.textContent=text;return td;}
function actionCell(td,p,action,label){const b=document.createElement('button');b.type='button';b.textContent=label;if(action==='ban')b.className='danger';b.addEventListener('click',()=>moderate(p,action));td.append(b);}
async function load(message=''){
 if(busy)return;busy=true;status('Loading…');
 try{
  const data=await request('users?'+new URLSearchParams({q:query,page:String(page)}));
  $('panel').hidden=false;$('identity').textContent='Signed in as '+data.admin;
  for(const key of ['accounts','online','banned','muted'])$(key).textContent=data[key];
  const rows=$('users');rows.replaceChildren();
  for(const p of data.players){const row=rows.insertRow();cell(row,p.name);const s=cell(row,p.online?'Online':'Offline');if(p.online)s.className='online';cell(row,[p.banned?'Banned':'',p.muted?'Muted':''].filter(Boolean).join(' / ')||'—');const td=cell(row,'');if(p.id===data.id||p.rank>=2){td.textContent='Protected';continue;}actionCell(td,p,p.banned?'unban':'ban',p.banned?'Unban':'Ban');actionCell(td,p,p.muted?'unmute':'mute',p.muted?'Unmute':'Mute');const preview=document.createElement('button');preview.type='button';preview.textContent='Review data';preview.addEventListener('click',()=>reviewData(p));td.append(preview);}
  if(!data.players.length){const td=rows.insertRow().insertCell();td.colSpan=4;td.textContent='No accounts found.';}
  $('prev').disabled=page===0;$('next').disabled=(page+1)*100>=data.matching;$('page').textContent=`Page ${page+1} · ${data.matching} accounts`;status(message);
 }catch(e){if(e.status===403){$('panel').hidden=true;$('identity').textContent='Access denied';status('Sign in to your administrator account on the game page first.');}else status(e.message);}
 finally{busy=false;}
}
async function reviewData(p){
 if(busy)return;busy=true;status('Reviewing account data…');
 try{
  const data=await request('erasure-preview?'+new URLSearchParams({id:p.id}));
  const lines=data.categories.map(x=>x.label+': '+x.count);
  alert('Data inventory for '+p.name+'\n\n'+lines.join('\n')+'\n\n'+data.note);
  status('Read-only review complete. No data deleted.');
 }catch(e){status(e.message);}finally{busy=false;}
}
async function moderate(p,action){if(busy||!confirm(`${action.toUpperCase()} ${p.name}? Their active session will disconnect.`))return;busy=true;let message;try{message=(await request('action',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({id:p.id,action})})).message;}catch(e){message=e.message;}finally{busy=false;}await load(message);}
$('searchform').addEventListener('submit',e=>{e.preventDefault();if(busy)return;query=$('search').value.trim();page=0;load();});$('refresh').onclick=()=>load();$('prev').onclick=()=>{if(!busy&&page>0){page--;load();}};$('next').onclick=()=>{if(!busy){page++;load();}};load();
