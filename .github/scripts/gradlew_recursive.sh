<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#171329">
<title>DREWELD POSITIVE AI · Modo privado</title>
<style>
:root{color-scheme:dark;--bg:#100e19;--panel:#1c1929;--line:#39334e;--accent:#9b7cff;--text:#f7f4ff;--muted:#b9b2cb}
*{box-sizing:border-box}body{margin:0;background:radial-gradient(ellipse at top,#292044,#100e19 58%);font:16px system-ui, sans-serif;color:var(--text);min-height:100vh;padding:22px}
main{max-width:560px;margin:0 auto}.brand{font-size:12px;letter-spacing:2px;color:#c8b8ff}.card{background:#1c1929;border:1px solid var(--line);border-radius:20px;padding:20px;margin-top:16px;box-shadow:0 12px 40px #0005}
h1{font-size:25px;margin:7px 0}h2{font-size:18px;margin:0 0 12px}.muted,small{color:var(--muted);line-height:1.5}
input{width:100%;padding:14px;border-radius:12px;border:1px solid #51486a;background:#100e19;color:white;font-size:17px;margin:8px 0 12px}
button{border:0;border-radius:12px;padding:13px 16px;font-weight:700;font-size:15px;background:var(--accent);color:#140f22;cursor:pointer}
button.secondary{background:#302a42;color:#eee8ff;border:1px solid #51486a}button.danger{background:#5a293b;color:white}
button:disabled{opacity:.5}.row{display:flex;gap:9px;flex-wrap:wrap}.row button{flex:1}
#app{display:none}.entry{padding:11px 0;border-bottom:1px solid var(--line);overflow-wrap:anywhere}.entry:last-child{border:0}
.pill{display:inline-block;border:1px solid #65568d;border-radius:30px;padding:4px 9px;color:#d8caff;font-size:12px}
.notice{font-size:13px;color:#d4cde2;background:#282338;border-radius:12px;padding:12px;line-height:1.5}
a{color:#c7b5ff}footer{font-size:12px;color:var(--muted);text-align:center;margin:20px 0}
</style>
</head>
<body>
<main>
 <div class="brand">DREWELD · POSITIVE AI</div>
 <h1>Modo privado móvil</h1>
 <p class="muted">Google como buscador principal · Historial cifrado en este navegador</p>

 <section class="card" id="setup">
  <h2>Crear tu PIN privado</h2>
  <p class="muted">Crea un PIN de 6 dígitos. No lo compartas ni lo olvides: no existe recuperación automática.</p>
  <input id="newpin" type="password" inputmode="numeric" maxlength="6" placeholder="Nuevo PIN de 6 dígitos" autocomplete="new-password">
  <input id="confirm" type="password" inputmode="numeric" maxlength="6" placeholder="Confirma tu PIN" autocomplete="new-password">
  <button id="create">Crear protección</button>
  <p id="setupmsg" class="muted" aria-live="polite"></p>
 </section>

 <section class="card" id="unlock" style="display:none">
  <h2>Desbloquear DREWELD</h2>
  <input id="pin" type="password" inputmode="numeric" maxlength="6" placeholder="PIN de 6 dígitos" autocomplete="current-password">
  <button id="unlockbtn">Desbloquear historial</button>
  <p id="unlockmsg" class="muted" aria-live="polite"></p>
 </section>

 <section id="app">
  <div class="card">
   <div class="row" style="align-items:center;justify-content:space-between">
    <h2>Buscar en Google</h2><span class="pill">Google</span>
   </div>
   <form id="searchform">
    <input id="query" type="search" placeholder="Escribe tu búsqueda..." required>
    <button type="submit" style="width:100%">Buscar en Google</button>
   </form>
   <p class="muted">La búsqueda se guardará cifrada aquí y después se abrirá Google. Google procesa la búsqueda y puede conservar sus propios registros según tu cuenta y configuración.</p>
  </div>
  <div class="card">
   <div class="row" style="justify-content:space-between;align-items:center">
    <h2>Historial DREWELD</h2><span class="pill" id="count">0 registros</span>
   </div>
   <div id="history"><p class="muted">Todavía no hay búsquedas guardadas.</p></div>
   <div class="row" style="margin-top:14px">
    <button class="secondary" id="lockbtn">Bloquear</button>
    <button class="danger" id="clearbtn">Borrar historial</button>
   </div>
  </div>
  <div class="card notice">
   <b>Privacidad:</b> el historial se cifra con tu PIN y se guarda en el almacenamiento local de este navegador. DREWELD no lo sincroniza ni lo envía a otros dispositivos. Esto no impide que Google, el proveedor de Internet o el propio Android procesen datos de conexión. Quien controle el teléfono y pueda borrar los datos del navegador puede eliminar el historial.
  </div>
 </section>
 <footer>No es un producto bancario ni una herramienta de anonimato. Usa un bloqueo de pantalla seguro en Android.</footer>
</main>
<script>
"use strict";
const $=id=>document.getElementById(id);
const META="dreweld_private_meta_v1", DATA="dreweld_private_data_v1";
let sessionKey=null, records=[];
const enc=new TextEncoder(), dec=new TextDecoder();
function b64(bytes){let s="";bytes.forEach(x=>s+=String.fromCharCode(x));return btoa(s)}
function unb64(s){return Uint8Array.from(atob(s),c=>c.charCodeAt(0))}
function validPin(p){return /^\d{6}$/.test(p)}
async function derive(pin,salt){
 const material=await crypto.subtle.importKey("raw",enc.encode(pin),"PBKDF2",false,["deriveKey"]);
 return crypto.subtle.deriveKey({name:"PBKDF2",salt,iterations:250000,hash:"SHA-256"},material,{name:"AES-GCM",length:256},false,["encrypt","decrypt"]);
}
async function encrypt(value,key){
 const iv=crypto.getRandomValues(new Uint8Array(12));
 const ciphertext=await crypto.subtle.encrypt({name:"AES-GCM",iv},key,enc.encode(JSON.stringify(value)));
 return {iv:b64(iv),ciphertext:b64(new Uint8Array(ciphertext))};
}
async function decrypt(payload,key){
 const plain=await crypto.subtle.decrypt({name:"AES-GCM",iv:unb64(payload.iv)},key,unb64(payload.ciphertext));
 return JSON.parse(dec.decode(plain));
}
async function persist(){
 const payload=await encrypt(records,sessionKey);
 localStorage.setItem(DATA,JSON.stringify(payload));
}
function render(){
 $("count").textContent=records.length+" registros";
 const box=$("history");box.innerHTML="";
 if(!records.length){box.innerHTML='<p class="muted">Todavía no hay búsquedas guardadas.</p>';return}
 [...records].reverse().forEach(r=>{
  const div=document.createElement("div");div.className="entry";
  const strong=document.createElement("strong");strong.textContent=r.q;
  const small=document.createElement("div");small.className="muted";small.textContent=new Date(r.t).toLocaleString();
  div.append(strong,small);box.append(div);
 });
}
function showApp(){ $("setup").style.display="none";$("unlock").style.display="none";$("app").style.display="block";render(); }
function lock(){sessionKey=null;records=[];$("app").style.display="none";$("pin").value="";$("unlock").style.display=localStorage.getItem(META)?"block":"none";$("setup").style.display=localStorage.getItem(META)?"none":"block";}
async function create(){
 const p=$("newpin").value,c=$("confirm").value;
 if(!validPin(p)){ $("setupmsg").textContent="El PIN debe tener exactamente 6 números.";return}
 if(p!==c){$("setupmsg").textContent="Los PIN no coinciden.";return}
 if(!crypto.subtle){$("setupmsg").textContent="Este navegador no permite cifrado seguro en este modo. Abre el archivo desde un sitio HTTPS.";return}
 try{
  const salt=crypto.getRandomValues(new Uint8Array(16));sessionKey=await derive(p,salt);records=[];
  const check=await encrypt({check:"DREWELD"},sessionKey);
  localStorage.setItem(META,JSON.stringify({salt:b64(salt),check}));
  await persist();$("newpin").value="";$("confirm").value="";showApp();
 }catch(e){$("setupmsg").textContent="No se pudo activar el cifrado. Usa Chrome actualizado y HTTPS."}
}
async function unlock(){
 const p=$("pin").value,meta=JSON.parse(localStorage.getItem(META)||"null");
 if(!meta){lock();return}
 if(!validPin(p)){ $("unlockmsg").textContent="Escribe tu PIN de 6 dígitos.";return}
 try{
  sessionKey=await derive(p,unb64(meta.salt));
  const test=await decrypt(meta.check,sessionKey);
  if(test.check!=="DREWELD")throw Error("PIN");
  const raw=localStorage.getItem(DATA);records=raw?await decrypt(JSON.parse(raw),sessionKey):[];
  $("pin").value="";$("unlockmsg").textContent="";showApp();
 }catch(e){sessionKey=null;$("unlockmsg").textContent="PIN incorrecto o datos dañados."}
}
$("create").addEventListener("click",create);
$("unlockbtn").addEventListener("click",unlock);
$("pin").addEventListener("keydown",e=>{if(e.key==="Enter")unlock()});
$("searchform").addEventListener("submit",async e=>{
 e.preventDefault();if(!sessionKey)return;
 const q=$("query").value.trim();if(!q)return;
 records.push({q,t:new Date().toISOString()});
 try{await persist();render();$("query").value="";window.open("https://www.google.com/search?q="+encodeURIComponent(q),"_blank","noopener,noreferrer");}
 catch(err){records.pop();alert("No se pudo guardar el historial. No se abrió Google.");}
});
$("lockbtn").addEventListener("click",lock);
$("clearbtn").addEventListener("click",async()=>{
 if(!sessionKey)return;
 if(confirm("¿Borrar permanentemente todo el historial guardado en este navegador?")){
  records=[];await persist();render();
 }
});
(function init(){
 if(!window.crypto?.subtle){$("setupmsg").textContent="Para cifrar el historial, abre esta página desde HTTPS en Chrome."}
 if(localStorage.getItem(META)){ $("setup").style.display="none";$("unlock").style.display="block"; }
})();
</script>
</body>
</html>