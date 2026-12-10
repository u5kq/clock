/* DAYLINE workspace interactions and Kawasaki label */
(()=>{
 const nav=document.getElementById("dayline-nav"),pages=document.getElementById("dayline-pages");
 if(!nav||!pages)return;
 const buttons=[...nav.querySelectorAll("button")];
 const ids=buttons.map(b=>b.dataset.page||b.textContent.trim().toLowerCase());
 let x=0,y=0;
 pages.addEventListener("touchstart",e=>{x=e.changedTouches[0].clientX;y=e.changedTouches[0].clientY},{passive:true});
 pages.addEventListener("touchend",e=>{const dx=e.changedTouches[0].clientX-x,dy=e.changedTouches[0].clientY-y;if(Math.abs(dx)<85||Math.abs(dx)<Math.abs(dy)*1.25)return;const i=buttons.findIndex(b=>b.getAttribute("aria-current")==="page");const n=Math.max(0,Math.min(buttons.length-1,i+(dx<0?1:-1)));buttons[n]?.click()},{passive:true});
 document.addEventListener("keydown",e=>{if(e.target.matches("input,textarea,select,button"))return;if(!["ArrowRight","ArrowLeft"].includes(e.key))return;const i=buttons.findIndex(b=>b.getAttribute("aria-current")==="page"),n=Math.max(0,Math.min(buttons.length-1,i+(e.key==="ArrowRight"?1:-1)));buttons[n]?.click()});
 const label=document.querySelector(".weather-card .eyebrow");if(label)label.textContent="KAWASAKI · WEATHER";
 const link=document.querySelector(".weather-card a");if(link){link.href="https://www.jma.go.jp/bosai/forecast/#area_type=offices&area_code=140000";link.textContent="川崎市 · 神奈川県東部"}
})();
