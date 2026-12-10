/* DAYLINE Workspace — local task list and focus timer */
(()=>{
 const nav=document.getElementById("dayline-nav"),pages=document.getElementById("dayline-pages");
 if(!nav||!pages||document.getElementById("dayline-workspace-page"))return;
 const esc=s=>String(s).replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
 const addPage=(id,label,title,desc)=>{
  const b=document.createElement("button");b.type="button";b.textContent=label;b.dataset.page=id;b.setAttribute("aria-label",label);nav.append(b);
  const p=document.createElement("section");p.className="dayline-page";p.id="dayline-"+id+"-page";p.setAttribute("aria-label",title);
  p.innerHTML='<div class="ws-shell"><div class="ws-overline">DAYLINE / '+id.toUpperCase()+'</div><h1 class="ws-heading">'+title+'</h1><div class="ws-subtitle">'+desc+'</div><div id="ws-content-'+id+'"></div></div>';
  pages.append(p);return {button:b,page:p};
 };
 const plan=addPage("workspace","PLAN","今日のタスク","小さなタスクを整理し、完了した項目を記録します。");
 const focus=addPage("focus","FOCUS","集中する時間","自分のペースで使えるシンプルなフォーカスタイマー。");
 const show=id=>{
  pages.querySelectorAll(".dayline-page").forEach(p=>{const on=p.id==="dayline-"+id+"-page";p.classList.toggle("is-active",on);p.setAttribute("aria-hidden",String(!on));});
  nav.querySelectorAll("button[data-page]").forEach(b=>b.setAttribute("aria-current",b.dataset.page===id?"page":"false"));
  try{localStorage.setItem("dayline_active_page",id)}catch(e){}
  window.scrollTo({top:0,behavior:"instant"});
 };
 plan.button.addEventListener("click",()=>show("workspace"));
 focus.button.addEventListener("click",()=>show("focus"));
 const planRoot=document.getElementById("ws-content-workspace");
 planRoot.innerHTML='<div class="ws-grid"><div class="ws-panel"><div class="ws-panel-title">TASK LIST / 今日やること</div><form class="ws-form" id="ws-task-form"><input class="ws-input" id="ws-task-input" maxlength="90" placeholder="タスクを入力…" autocomplete="off" aria-label="新しいタスク"><button class="ws-button" type="submit">追加する ＋</button></form><div class="ws-list" id="ws-task-list" aria-live="polite"></div><div class="ws-section-note">タスクはこの端末のブラウザ内に保存されます。別の端末とは自動同期されません。</div></div><div class="ws-panel"><div class="ws-panel-title">TODAY / 今日の記録</div><div class="ws-stat"><span>登録タスク</span><strong id="ws-total">0</strong></div><div class="ws-stat"><span>完了タスク</span><strong id="ws-done">0</strong></div><div class="ws-stat"><span>達成率</span><strong id="ws-rate">0%</strong></div><div class="ws-stat"><span>集中した時間</span><strong id="ws-minutes">0分</strong></div></div></div>';
 const form=document.getElementById("ws-task-form"),input=document.getElementById("ws-task-input"),list=document.getElementById("ws-task-list");
 let tasks=[];try{tasks=JSON.parse(localStorage.getItem("dayline_tasks")||"[]");if(!Array.isArray(tasks))tasks=[];}catch(e){tasks=[];}
 const saveTasks=()=>{try{localStorage.setItem("dayline_tasks",JSON.stringify(tasks));}catch(e){}};
 const renderTasks=()=>{
  list.innerHTML="";
  if(!tasks.length){list.innerHTML='<div class="ws-empty">まだタスクはありません。最初の一つを追加してみましょう。</div>';}
  tasks.forEach(task=>{
   const row=document.createElement("label");row.className="ws-task"+(task.done?" done":"");
   const check=document.createElement("input");check.type="checkbox";check.checked=!!task.done;check.setAttribute("aria-label",task.text+"を完了にする");
   const text=document.createElement("span");text.textContent=task.text;
   const del=document.createElement("button");del.type="button";del.className="ws-delete";del.textContent="×";del.setAttribute("aria-label","タスクを削除");
   check.addEventListener("change",()=>{task.done=check.checked;saveTasks();renderTasks();});
   del.addEventListener("click",e=>{e.preventDefault();tasks=tasks.filter(t=>t.id!==task.id);saveTasks();renderTasks();});
   row.append(check,text,del);list.append(row);
  });
  const done=tasks.filter(t=>t.done).length,total=tasks.length;
  document.getElementById("ws-total").textContent=total;
  document.getElementById("ws-done").textContent=done;
  document.getElementById("ws-rate").textContent=(total?Math.round(done/total*100):0)+"%";
 };
 form.addEventListener("submit",e=>{e.preventDefault();const value=input.value.trim();if(!value)return;tasks.unshift({id:Date.now().toString(36)+Math.random().toString(36).slice(2,6),text:value,done:false});input.value="";saveTasks();renderTasks();input.focus();});
 renderTasks();
 const focusRoot=document.getElementById("ws-content-focus");
 focusRoot.innerHTML='<div class="ws-focus-layout"><div class="ws-dial-wrap"><div class="ws-dial" id="ws-dial" role="img" aria-label="集中タイマーの残り時間"><div class="ws-dial-inner"><div class="ws-timer" id="ws-timer">25:00</div><div class="ws-timer-label" id="ws-timer-label">READY TO FOCUS</div></div></div></div><div class="ws-panel"><div class="ws-panel-title">SESSION / セッション設定</div><div class="ws-subtitle">集中する長さを選んでスタートします。</div><div class="ws-presets"><button class="ws-preset" data-min="15" aria-pressed="false">15 MIN</button><button class="ws-preset" data-min="25" aria-pressed="true">25 MIN</button><button class="ws-preset" data-min="50" aria-pressed="false">50 MIN</button></div><div class="ws-controls"><button class="ws-button" id="ws-start">スタート</button><button class="ws-button ghost" id="ws-reset">リセット</button></div><div class="ws-progress-bar"><span id="ws-progress"></span></div><div class="ws-focus-note" id="ws-focus-message" aria-live="polite">準備ができたらスタート。途中で一時停止・再開できます。</div><div class="ws-section-note">タイマーはこのページを開いている間に動作します。完了したセッションの時間だけ、今日の記録に加算します。</div></div></div>';
 let duration=25*60,remaining=duration,startedAt=0,elapsedBefore=0,ticker=null,running=false;
 const timer=document.getElementById("ws-timer"),dial=document.getElementById("ws-dial"),label=document.getElementById("ws-timer-label"),start=document.getElementById("ws-start"),reset=document.getElementById("ws-reset"),progress=document.getElementById("ws-progress"),message=document.getElementById("ws-focus-message");
 const todayKey="dayline_focus_minutes_"+new Date().toLocaleDateString("en-CA");
 const getMinutes=()=>{try{return Number(localStorage.getItem(todayKey)||0)||0}catch(e){return 0}};
 const updateMinutes=()=>{const el=document.getElementById("ws-minutes");if(el)el.textContent=getMinutes()+"分";};
 const renderTimer=()=>{
  const m=Math.floor(remaining/60),s=remaining%60;timer.textContent=String(m).padStart(2,"0")+":"+String(s).padStart(2,"0");
  const pct=duration?((duration-remaining)/duration)*100:0;dial.style.setProperty("--progress",(pct*3.6)+"deg");progress.style.width=pct+"%";
 };
 const stop=()=>{if(ticker)clearInterval(ticker);ticker=null;running=false;start.textContent="再開";label.textContent="PAUSED";};
 const tick=()=>{
  remaining=Math.max(0,duration-elapsedBefore-Math.floor((Date.now()-startedAt)/1000));renderTimer();
  if(remaining<=0){stop();label.textContent="SESSION COMPLETE";message.textContent="セッション完了。おつかれさまでした。";const total=getMinutes()+Math.round(duration/60);try{localStorage.setItem(todayKey,String(total));}catch(e){}updateMinutes();start.textContent="もう一度";elapsedBefore=0;remaining=duration;}
 };
 const begin=()=>{if(running)return;if(remaining===duration&&elapsedBefore===0)message.textContent="集中中です。必要に応じて一時停止できます。";startedAt=Date.now();running=true;label.textContent="FOCUSING";start.textContent="一時停止";ticker=setInterval(tick,250);};
 start.addEventListener("click",()=>{if(running){elapsedBefore+=Math.floor((Date.now()-startedAt)/1000);remaining=Math.max(0,duration-elapsedBefore);stop();renderTimer();}else if(remaining===0){elapsedBefore=0;remaining=duration;renderTimer();begin();}else begin();});
 reset.addEventListener("click",()=>{stop();elapsedBefore=0;remaining=duration;label.textContent="READY TO FOCUS";start.textContent="スタート";message.textContent="タイマーをリセットしました。";renderTimer();});
 focusRoot.querySelectorAll(".ws-preset").forEach(btn=>btn.addEventListener("click",()=>{if(running)stop();duration=Number(btn.dataset.min)*60;remaining=duration;elapsedBefore=0;focusRoot.querySelectorAll(".ws-preset").forEach(x=>x.setAttribute("aria-pressed",String(x===btn)));label.textContent="READY TO FOCUS";start.textContent="スタート";message.textContent="時間を設定しました。";renderTimer();}));
 renderTimer();updateMinutes();
 document.addEventListener("visibilitychange",()=>{if(running&&document.hidden)tick();});
})();