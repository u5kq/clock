/* DAYLINE workspace polish — shared navigation is owned by dayline-v2.js.
   Keep this file limited to location labels to avoid duplicate swipe/key handlers. */
(()=>{
 const weather=document.querySelector(".weather-card");
 if(!weather)return;
 const label=weather.querySelector(".eyebrow");
 if(label)label.textContent="KAWASAKI · WEATHER";
 const link=weather.querySelector("a");
 if(link){
  link.href="https://www.jma.go.jp/bosai/forecast/#area_type=offices&area_code=140000";
  link.textContent="川崎市 · 神奈川県東部";
  link.setAttribute("aria-label","川崎市周辺の気象庁・神奈川県東部の天気予報を開く");
 }
})();