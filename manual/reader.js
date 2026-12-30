'use strict'
function manualSearch(rows) {
 const one=s=>document.querySelector(s),field=one('#query'),clear=one('#reset'),section=one('#hits'),ul=one('#hits ul'),nav=one('#routes'),found=one('#found')
 const norm=s=>s.normalize('NFKC').toLowerCase().replace(/[‐‑–−ー_-]/g,'').replace(/[\u30a1-\u30f6]/g,c=>String.fromCharCode(c.charCodeAt(0)-96)).replace(/わいふぁい|無線lan/g,'wifi').replace(/ばっくあっぷ/g,'backup').replace(/ふぁいあうぉる|ふぁいやうぉる/g,'firewall').replace(/繋が/g,'つなが').replace(/[\s、。「」『』()［\]]/g,'')
 const index=rows.map(([n,short,ti,key,body])=>({n,d:[short,ti,key,body].map(norm)}))
 function search(){
  let terms=[...new Set(field.value.replace(/wi[\s‐‑–−_-]*fi/gi,'wifi').trim().split(/\s+/).map(norm).filter(Boolean))]
  let match=[]
  if(terms.length)for(let x of index){
   let scores=terms.map(w=>x.d.findIndex(s=>s.includes(w)))
   if(scores.every(p=>p>=0))match.push([x.n,scores.reduce((a,b)=>a+b,0)])
  }
  match.sort((a,b)=>a[1]-b[1]||a[0]-b[0])
  found.textContent=terms.length?'全'+rows.length+'章のうち'+match.length+'章が該当':''
  one('.nothing').hidden=match.length>0
  section.hidden=terms.length===0
  clear.hidden=!field.value
  nav.hidden=!!match.length
  one('#contents').hidden=!!match.length
  ul.replaceChildren()
  for(const [n]of match){
   let li=one('.topics li[data-num="'+n+'"]').cloneNode(true)
   let label=document.createElement('small')
   label.textContent=rows[n-1][2]
   if(label.textContent!==li.querySelector('span:nth-child(2)').textContent)li.querySelector('span:nth-child(2)').append(label)
   ul.append(li)
  }
 }
 function reset(){field.value='';search()}
 clear.addEventListener('click',()=>{reset();field.focus()})
 field.addEventListener('input',search)
 field.addEventListener('keydown',e=>{if(e.isComposing)return;if(e.key==='Escape')reset();if(e.key==='Enter'&&ul.children.length===1)ul.querySelector('a').click()})
 const sync=()=>{if(location.hash==='#query')field.focus();if(location.hash==='#contents'||/^#group\d+/.test(location.hash))reset()}
 document.querySelectorAll('a[href="#contents"]').forEach(a=>a.addEventListener('click',reset))
 one('.lookup').hidden=false
 window.addEventListener('hashchange',sync)
 window.addEventListener('pageshow',()=>{search();if(location.hash==='#query')sync()})
 sync()
}
;(()=>{
 const dialog=document.getElementById('viewer')
 if(!dialog?.showModal)return
 const photo=dialog.querySelector('img'),pane=dialog.querySelector('.plane'),zoom=document.getElementById('zoom')
 let base,level=1
 function size(n){
  level=n
  const w=Math.min(base.naturalWidth||base.width,pane.clientWidth,Math.max(240,pane.clientHeight)*base.width/base.height)
  const h=w*base.height/base.width
  photo.style.width=Math.round(w*n)+'px';photo.style.height=Math.round(h*n)+'px'
  zoom.textContent=n===1?'2倍':n===2?'3倍':'全体'
  pane.scrollLeft=0;pane.scrollTop=0
 }
 for(const a of document.querySelectorAll('.zoomable')){
  a.addEventListener('click',ev=>{
   if(ev.ctrlKey||ev.metaKey||ev.altKey||ev.shiftKey)return
   ev.preventDefault();base=a.querySelector('img')
   photo.src=base.src;photo.alt=base.alt
   dialog.querySelector('p').textContent=base.alt
   dialog.showModal();size(1)
  })
 }
 photo.onclick=zoom.onclick=()=>size(level===1?2:level===2?3:1)
 document.getElementById('close').onclick=()=>dialog.close()
 dialog.onclose=()=>{base=null;photo.removeAttribute('src')}
 window.addEventListener('resize',()=>{if(dialog.open&&base)size(level)})
 if('IntersectionObserver'in window){
  const links=[...document.querySelectorAll('.toc ol a')]
  const update=()=>{let h=links.filter(a=>document.getElementById(a.hash.slice(1)).getBoundingClientRect().top<=innerHeight*.33).at(-1)
   for(let a of links)if(a===h)a.setAttribute('aria-current','location');else a.removeAttribute('aria-current')}
  if(links.length){let busy=false;window.addEventListener('scroll',()=>{if(!busy){busy=true;requestAnimationFrame(()=>{update();busy=false})}},{passive:true});update()}
 }
})()
;(()=>{
 const zones=[...document.querySelectorAll('.copy .table,.copy .snippet')]
 if(!zones.length)return
 const adjust=node=>{
  const wide=node.scrollWidth>node.clientWidth+1
  node.previousElementSibling.hidden=!wide
  if(wide)node.tabIndex=0
  else node.removeAttribute('tabindex')
 }
 const size='ResizeObserver'in window?new ResizeObserver(items=>items.forEach(item=>adjust(item.target))):null
 for(const node of zones){
  let label=document.createElement('small')
  label.className='pan';label.textContent='左右にスクロールできます　↔'
  node.before(label);adjust(node);size?.observe(node)
 }
 if(!size)window.addEventListener('resize',()=>zones.forEach(adjust))
})()
