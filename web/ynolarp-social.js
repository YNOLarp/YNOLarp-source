'use strict';
(() => {
 const $ = id => document.getElementById(id);
 const dialog = $('larpSocial'), list = $('larpSocialList'), message = $('larpSocialStatus');
 let tab='online', signedIn=false, generation=0, busy=false, loading=false;
 const status=s=>{message.textContent=s;};
 async function request(path,options){
  const r=await fetch('/api/larp/'+path,{cache:'no-store',...options});
  let data;try{data=await r.json();}catch{throw Error('Server response unavailable');}
  if(!r.ok)throw Error(data.message||'Request failed');return data;
 }
 function button(text, fn){const b=document.createElement('button');b.type='button';b.textContent=text;b.addEventListener('click',fn);return b;}
 function render(players){
  list.replaceChildren();
  if(!players.length){list.textContent=tab==='online'?'No visible players online.':'No friends or requests yet.';return;}
  for(const p of players){
   const row=document.createElement('div');row.className='social-row';
   const who=document.createElement('div');who.className='who';
   const dot=document.createElement('i');dot.className='social-dot'+(p.online?' on':'');
   const name=document.createElement('span');name.textContent=p.name+(p.self?' (you)':'');
   const info=document.createElement('small');info.textContent=' · '+(tab==='online'?(p.account?'Member':'Guest'):(p.status==='incoming'?'Request received':p.status==='pending'?'Request sent':p.online?'Online':'Offline'));
   who.append(dot,name,info);row.append(who);
   if(tab==='online'&&signedIn&&p.account&&!p.self)row.append(button('Add friend',()=>change(p.name,'add')));
   if(tab==='friends'){
    if(p.status==='incoming')row.append(button('Accept',()=>change(p.name,'add')));
    row.append(button(p.status==='friend'?'Remove':p.status==='incoming'?'Decline':'Cancel',()=>{if(confirm('Remove this friendship or request?'))change(p.name,'remove');}));
   }
   list.append(row);
  }
 }
 async function refresh(){
  if(!dialog.open||busy||loading)return;
  loading=true;const g=generation;
  try{
   const data=await request(tab);
   if(g===generation&&dialog.open)render(data);
  }catch(e){if(g===generation&&dialog.open){list.textContent='';status(e.message);}}
  finally{loading=false;if(g!==generation&&dialog.open)refresh();}
 }
 function select(next){tab=next;generation++;$('larpOnlineTab').setAttribute('aria-selected',String(tab==='online'));$('larpFriendsTab').setAttribute('aria-selected',String(tab==='friends'));$('larpFriendForm').hidden=!(tab==='friends'&&signedIn);list.textContent='';status('');if(tab==='friends'&&!signedIn){status('Log in to manage friends.');return;}refresh();}
 async function change(username,action){
  if(busy)return;busy=true;
  try{const data=await request('friends',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({username,action})});status(data.message);$('larpFriendUser').value='';}
  catch(e){status(e.message);}
  finally{busy=false;refresh();}
 }
 $('larpSocialButton').addEventListener('click',async()=>{
  signedIn=false;dialog.showModal();status('Loading...');
  try{const r=await fetch('/api/info',{cache:'no-store'});if(r.ok)signedIn=!!(await r.json()).registered;}catch{}
  if(dialog.open)select('online');
 });
 $('larpOnlineTab').addEventListener('click',()=>select('online'));
 $('larpFriendsTab').addEventListener('click',()=>select('friends'));
 $('larpSocialClose').addEventListener('click',()=>dialog.close());
 $('larpFriendForm').addEventListener('submit',e=>{e.preventDefault();change($('larpFriendUser').value.trim(),'add');});
 dialog.addEventListener('close',()=>{generation++;});
 setInterval(()=>{if(dialog.open&&(tab==='online'||signedIn))refresh();},5000);
})();
