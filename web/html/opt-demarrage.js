const T=k=>(window.DMP_I18N&&window.DMP_I18N[k])||k;
const agir=async(svc,act,btn)=>{
  btn.disabled=true;btn.textContent=T('opt.en_cours');
  try{await fetch('/api/boot-action',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({service:svc,action:act})});}catch(e){}
  run(true);
};
const run=async(nocache)=>{
  const lang=window.DMP_LANG||'fr',r=document.getElementById('resume'),p=document.getElementById('pistes');
  try{
    const d=await(await fetch('/api/boot_opt?lang='+lang+(nocache?'&_='+Date.now():''))).json();
    r.style.whiteSpace='pre-line';r.textContent=d.resume||T('opt.aucune_donnee');p.innerHTML='';
    (d.pistes||[]).forEach(x=>{
      const c=document.createElement('div');c.className='carte';
      c.style.borderLeftColor=x.actif?(x.risque==='prudence'?'#e67e22':'#27ae60'):'#7f8c8d';
      const titre=document.createElement('strong');titre.textContent=x.titre;
      const exp=document.createElement('p');exp.style.margin='8px 0';exp.textContent=x.explication;
      const rap=document.createElement('p');rap.style.cssText='margin:6px 0;font-size:13px;color:#555';
      rap.textContent=T('opt.rappel_reactiver')+'\nsudo systemctl enable --now '+x.id;
      rap.style.whiteSpace='pre-line';
      const st=document.createElement('div');st.style.cssText='font-size:13px;font-weight:bold;margin:8px 0;color:'+(x.actif?'#27ae60':'#7f8c8d');
      st.textContent=x.actif?T('opt.etat_actif'):T('opt.etat_inactif');
      const b=document.createElement('button');b.className='btn';b.style.background=x.actif?'#e67e22':'#27ae60';
      b.textContent=x.actif?T('opt.btn_desactiver'):T('opt.btn_reactiver');
      b.onclick=()=>agir(x.id,x.actif?'disable':'enable',b);
      c.appendChild(titre);c.appendChild(exp);c.appendChild(rap);c.appendChild(st);c.appendChild(b);p.appendChild(c);
    });
    if(!d.pistes||!d.pistes.length)p.textContent=T('opt.rien_a_optimiser');
  }catch(e){r.textContent=T('opt.en_preparation');p.textContent='';}
};
if(window.DMP_I18N&&Object.keys(window.DMP_I18N).length)run(false);
else document.addEventListener('dmp-i18n-prete',()=>run(false),{once:true});
