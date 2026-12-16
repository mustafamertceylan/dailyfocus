# Çizimler 108 birimlik uyarlanır simge tuvalinde; görünen alan 18..90.
I=[
('gun','Gün doğumu','Yeni gün, ufuk çizgisi ve altında sayfa satırları. "Günlük" fikrini en doğrudan anlatan bu.',
 '#173F5F','<path d="M37 60a17 17 0 0 1 34 0z" fill="#FFD25A"/><path d="M54 29v7M32.5 38l5 5M75.5 38l-5 5" stroke="#FFD25A" stroke-width="5" stroke-linecap="round"/><path d="M29 66h50M39 77h30" stroke="#fff" stroke-width="6" stroke-linecap="round"/>'),
('odak','Odak halkası','Günün ilerlemesi dolan bir halka, ortada tek bir iş. Uygulamanın adına en yakın olan.',
 '#12363A','<circle cx="54" cy="54" r="22" fill="none" stroke="#3F6B6C" stroke-width="9"/><path d="M54 32a22 22 0 1 1-22 22" fill="none" stroke="#FFC629" stroke-width="9" stroke-linecap="round"/><circle cx="54" cy="54" r="7.5" fill="#fff"/>'),
('harf','D harfi','DailyFocus\'un D\'si, içine oyulmuş tikle. En sade ve en kurumsal duran.',
 '#F4B92E','<path d="M35 30h18a24 24 0 0 1 0 48H35a3 3 0 0 1-3-3V33a3 3 0 0 1 3-3z" fill="#17262E"/><path d="M42 55l8.5 8.5L65 46" fill="none" stroke="#F4B92E" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>'),
('takvim','Bugün','Sade bir takvim: dokuz gün, biri bugün. Küçük boyda da hemen okunuyor.',
 '#F5F7F6',''.join(f'<circle cx="{x}" cy="{y}" r="5" fill="#8DA3AE"/>' for y in (36,54,72) for x in (36,54,72) if (x,y)!=(54,54))+'<rect x="43.5" y="43.5" width="21" height="21" rx="6.5" fill="#D8412F"/>'),
('ayrac','Ayraç','Ajandanın kaldığın yeri gösteren kurdelesi. Defter fikri var ama kâğıt ve tik yok.',
 '#8F1D3F','<path d="M39 28h30a3 3 0 0 1 3 3v46a2 2 0 0 1-3.2 1.6L54 67.500 39.200 78.600A2 2 0 0 1 36 77V31a3 3 0 0 1 3-3z" fill="#FFE3B0"/><circle cx="54" cy="47" r="7.500" fill="#8F1D3F"/>'),
('imza','M imzası','Senin M\'n ve noktası. Açılıştaki M.M.C. yazısıyla aynı dili konuşan kişisel seçenek.',
 '#1B2226','<path d="M33 71V39l16 20 16-20v32" fill="none" stroke="#F3F5F4" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="77" cy="70.500" r="5" fill="#C3E04A"/>'),
]
def svg(i,cls=''):
    _,n,_,bg,art=i
    return f'<svg class="ic {cls}" viewBox="18 18 72 72" aria-hidden="true"><rect x="18" y="18" width="72" height="72" fill="{bg}"/>{art}</svg>'
SIG='<svg class="sig" viewBox="68 30 68 20" aria-hidden="true"><path d="M71 48V32l6 9 6-9v16M94 48V32l6 9 6-9v16M129 35.200a8 8 0 1 0 0 9.600" fill="none" stroke="currentColor" stroke-width="1.800" stroke-linecap="round" stroke-linejoin="round"/><g fill="currentColor"><circle cx="88" cy="47.200" r="1.100"/><circle cx="111" cy="47.200" r="1.100"/><circle cx="133" cy="47.200" r="1.100"/></g></svg>'
cards=''.join(f'''<section class="opt"><div class="lead">{svg(i,'big')}<div><h2>{k}. {i[1]}</h2><p>{i[2]}</p></div></div>
<div class="uses"><div class="home">{svg(i)}<span>DailyFocus</span></div><div class="home dark">{svg(i)}<span>DailyFocus</span></div><div class="sp">{svg(i)}{SIG}</div><div class="sp night">{svg(i)}{SIG}</div></div></section>''' for k,i in enumerate(I,1))
open('index.html','w',encoding='utf-8').write('''<!DOCTYPE html>
<html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>DailyFocus simge seçenekleri</title>
<meta name="description" content="DailyFocus için altı uygulama simgesi; ana ekranda ve açılış ekranında.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans+Condensed:wght@600&family=IBM+Plex+Sans:wght@400;500&display=swap">
<style>
:root{color-scheme:light dark;--bg:light-dark(#F7F9F9,#172025);--ink:light-dark(#182023,#E3E9EA);--soft:light-dark(#4A565A,#AFBCC0);--rule:light-dark(#C9D4D8,#33424A)}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}body{margin:0;background:var(--bg);color:var(--ink);font:400 16px/1.5 "IBM Plex Sans",Roboto,sans-serif}
main{max-width:1080px;margin:auto;padding:40px 20px 56px}
h1,h2{font-family:"IBM Plex Sans Condensed","Roboto Condensed",sans-serif;font-weight:600;line-height:1.1;margin:0}
h1{font-size:clamp(32px,6vw,46px)}h2{font-size:27px}p{margin:8px 0 0;color:var(--soft);max-width:56ch}
.opt{display:grid;grid-template-columns:minmax(0,1fr) auto;gap:32px;align-items:center;padding-block:32px;border-bottom:1px solid var(--rule)}
.lead{display:grid;grid-template-columns:132px minmax(0,1fr);gap:24px;align-items:center}
.ic{border-radius:26%;display:block}.big{width:100%}.opt .big{box-shadow:0 0 0 1px var(--rule)}
.uses{display:flex;gap:12px}
.home,.sp{width:104px;height:190px;border-radius:14px;display:flex;flex-direction:column;align-items:center;justify-content:center;border:1px solid var(--rule)}
.home{background:#B9CBD3;color:#14212A;font-size:12px;gap:6px}.home.dark{background:#26333F;color:#fff}.home .ic{width:52px}
.sp{background:#F7F9F9;color:#4A565A;position:relative}.sp.night{background:#172025;color:#AFBCC0}.sp .ic{width:50px}.sig{position:absolute;bottom:20px;width:34px}
@media(max-width:860px){.opt{grid-template-columns:minmax(0,1fr);gap:20px}.lead{grid-template-columns:104px minmax(0,1fr);gap:18px}.uses{gap:8px}.home,.sp{flex:1;width:auto;height:150px}.home span{font-size:11px}.home .ic,.sp .ic{width:44px}.sig{bottom:14px}}
</style></head><body><main><h1>Altı yeni simge</h1><p>Her birinin yanında ana ekrandaki ve M.M.C. yazılı açılış ekranındaki hâli var, açık ve koyu zeminde.</p>'''+cards+'</main></body></html>')
