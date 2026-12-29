local UI=require("game.ui.ui")
local V=require("game.ui.visual")
local C=require("game.data.content")
local R=require("game.core.run")
local B=require("game.core.battle")
local Map=require("game.core.map")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Events=require("game.core.events")
local Achievements=require("game.core.achievements")
local Progress=require("game.core.progress")
local Actions=require("game.data.actions")
local Status=require("game.core.status")
local U=require("game.core.util")
local EC=require("game.data.enemy_combat")
local Replay=require("game.core.replay")
local Dice=require("game.ui.dice3d")
local S={}
local A
local function T(en,pl) return A.data.settings.lang=="pl" and pl or en end
local function name(entry) return T(entry.en,entry.pl) end
local function class(p) return C.find(C.classes,p.class) end
local function save() A:save() end
local function refresh() save(); UI.focus=0; UI.buttons={} end
local function button(...) UI.button(...) end
local function heading(title,sub)
  UI.text(title,48,32,1184,"title","gold")
  if sub then UI.text(sub,50,91,1180,"small","muted") end
  UI.line(48,120,1232,120,"border")
end
local function back(label,fn)
  button(label or T("Back","Wróć"),1020,645,212,48,fn or function() A:go("menu") end,"escape")
end
local function runHeader(r,title,sub)
  heading(title,sub)
  local p=r.player
  UI.panel(710,26,522,76)
  UI.text(name(class(p)).."  |  "..T("Level ","Poziom ")..p.level.."  |  "..T("Gold ","Złoto ")..r.gold,726,36,490,"small","white")
  UI.bar(726,66,300,14,p.hp,p.maxhp,"green")
  UI.text(p.hp.."/"..p.maxhp.." HP   XP "..p.xp.."/"..p.level*20,1035,62,185,"tiny","muted")
end
local function goMenu() A:go("menu") end
local function runBack()
  button(T("Equipment [I]","Ekwipunek [I]"),792,645,210,48,function() A.inventory=true;UI.focus=0;UI.buttons={} end,"i",{font="small"})
  back(T("Save & menu","Zapisz i wróć"),goMenu)
end
function S.menu()
  V.bg("menu",.20)
  UI.color("dark",.72);love.graphics.rectangle("fill",0,0,425,720)
  for i=0,15 do UI.color("dark",.72*(1-i/16));love.graphics.rectangle("fill",425+i*17,0,17,720) end
  UI.color("dark",.68);love.graphics.rectangle("fill",710,128,484,438)
  UI.text("DICED",64,146,590,"hero","gold")
  UI.text("FRONTLINES",64,217,640,"hero","white")
  UI.text(T("A tactical journey through a world ruled by chance.","Taktyczna wyprawa przez świat rządzony przez los."),68,309,570,"medium","muted")
  UI.line(68,380,606,380,"gold",2)
  UI.text("2.0  /  "..T("Dice & Energy 0.9","Dice & Energy 0.9"),68,394,550,"small","muted")
  local live=A.data.run and A.data.run.screen~="result"
  local list={
    {T("New run","Nowa rozgrywka"),function() A:go(live and "confirm" or "classselect") end,"n"},
    {T("Continue","Kontynuuj"),function() A:go("run") end,"c",not live},
    {T("Collection","Kolekcja"),function() A:go("collection") end,"o"},
    {T("Settings","Ustawienia"),function() A:go("settings") end,"s"},
    {T("Quit","Wyjdź"),function() love.event.quit() end,"escape"}
  }
  for i,v in ipairs(list) do button(v[1],740,166+(i-1)*70,420,55,v[2],v[3],{disabled=v[4],primary=i==1}) end
  UI.text(T("Mouse • Tab / arrows • Enter","Mysz • Tab / strzałki • Enter"),742,530,420,"tiny","muted","center")
end
function S.confirm()
  heading(T("Start a new run?","Rozpocząć nową rozgrywkę?"))
  UI.text(T("Your active campaign or endless run will be replaced when you start the new game.","Bieżąca kampania lub tryb Endless zostanie zastąpiony po rozpoczęciu nowej gry."),180,240,920,"medium","white","center")
  button(T("Choose a class","Wybierz klasę"),290,340,330,56,function() A:go("classselect") end,"return",{primary=true})
  button(T("Cancel","Anuluj"),660,340,330,56,goMenu,"escape")
end
function S.classselect()
  heading(T("Choose your hero","Wybierz bohatera"),T("Each class has one fixed attack die; maximum triggers its special.","Każda klasa ma jedną stałą kość ataku; maksimum uruchamia atak specjalny."))
  for i,c in ipairs(C.classes) do
    local x=48+((i-1)%4)*300; local y=142+math.floor((i-1)/4)*198
    local locked=not R.unlocked(c,A.data.profile)
    local hover=UI.hit(x,y,284,184,function() A.classID=c.id end,tostring(i),locked)
    UI.panel(x,y,284,184,(A.classID==c.id or hover) and "raised" or "panel")
    if A.classID==c.id or hover then UI.rect(x,y,284,184,"gold","line") end
    if not V.image("assets/characters/portraits/"..c.id..".png",x+5,y+5,100,103,locked and .48 or 1) then
      V.sprite("characters",c.id,"idle",x+4,y+3,108,116,locked and "muted" or "gold",A.visualTime,1,locked and .50 or 1)
    end
    UI.text(name(c),x+108,y+12,168,"medium",locked and "muted" or "white")
    UI.art("assets/dice/d"..c.die..".png",x+110,y+44,46,46,"gold")
    UI.text("d"..c.die.."  ·  "..c.hp.." HP",x+158,y+53,120,"tiny","muted")
    UI.text(T(c.skill,c.skillPL),x+12,y+110,260,"small","gold")
    UI.text(T(c.desc,c.descPL),x+12,y+132,260,"tiny","muted")
    if locked then
      local req={chapter=T("Defeat a chapter boss","Pokonaj bossa rozdziału"),elite=T("Defeat a mini-boss","Pokonaj minibossa"),campaign=T("Win the campaign","Ukończ kampanię")}
      UI.text(req[c.unlock],x+12,y+163,260,"tiny","red")
    end
  end
  button(T("Campaign","Kampania"),48,550,150,43,function() A.mode="campaign" end,nil,{selected=A.mode=="campaign",font="small"})
  button("Endless",206,550,145,43,function() A.mode="endless" end,nil,{selected=A.mode=="endless",font="small"})
  A.difficulty=A.difficulty or 1
  for i,d in ipairs(Progress.difficulties) do
    button(name(d)..(i>A.data.profile.difficulty and " *" or ""),370+(i-1)*147,550,138,43,function() A.difficulty=i end,nil,{selected=A.difficulty==i,disabled=i>A.data.profile.difficulty,font="small"})
  end
  UI.text(T("Seed (blank = random)","Seed (pusty = losowy)"),48,604,330,"tiny","muted")
  local seed=A.seedText or ""
  button(seed=="" and T("Random","Losowy") or seed,48,624,306,49,function() A.seedEditing=true;if love.keyboard and love.keyboard.setTextInput then love.keyboard.setTextInput(true) end end,nil,{selected=A.seedEditing,font="small"})
  button(T("Clear","Wyczyść"),365,624,100,49,function() A.seedText="" end,nil,{font="small"})
  local active=A.data.run and A.data.run.screen~="result"
  UI.text(active and T("Starting replaces your active run.","Rozpoczęcie zastąpi aktywny run.") or T("Difficulty unlocks after winning the campaign.","Trudności odblokowują się po wygranej kampanii."),480,615,350,"tiny",active and "red" or "muted")
  button(T("Begin run","Rozpocznij"),870,550,362,54,function()
    local r=R.new(A.classID,A.mode,A.data.profile,A.seedText,A.difficulty)
    if r then
      R.abandon(A.data.run,A.data.profile);A.data.run=r; A.seedEditing=nil
      if love.keyboard and love.keyboard.setTextInput then love.keyboard.setTextInput(false) end
      A.mapZoom=1;A.mapOffset=0;A.mapKey=nil;A:go("run"); save()
    end
  end,"return",{primary=true})
  back()

end
function S.settings()
  heading(T("Settings","Ustawienia"))
  UI.text(T("Language","Język"),100,200,300,"medium")
  button("English",440,188,220,54,function() A.data.settings.lang="en"; save() end,nil,{selected=A.data.settings.lang=="en"})
  button("Polski",676,188,220,54,function() A.data.settings.lang="pl"; save() end,nil,{selected=A.data.settings.lang=="pl"})
  UI.text(T("Fullscreen","Pełny ekran"),100,304,300,"medium")
  button(A.data.settings.fullscreen and T("On","Włączony") or T("Off","Wyłączony"),440,290,456,54,function() A:fullscreen() end,nil,{font="medium"})
  UI.text(T("Combat speed","Tempo walki"),100,405,300,"medium")
  for i,v in ipairs({1,1.5,2}) do button("×"..v,440+(i-1)*154,391,144,54,function() A.data.settings.speed=v;save() end,nil,{selected=A.data.settings.speed==v}) end
  UI.text(T("Sound effects","Efekty dźwiękowe"),100,505,300,"medium")
  button(A.data.settings.sound and T("On","Włączone") or T("Off","Wyłączone"),440,491,456,54,function() A.data.settings.sound=not A.data.settings.sound;save() end)
  back()
end
function S.collection()
  heading(T("Collection","Kolekcja"),T("Permanent unlocks and cosmetics.","Trwałe odblokowania i kosmetyka."))
  local p=A.data.profile
  UI.panel(48,145,1184,75)
  UI.text(T("Runs: ","Rozgrywki: ")..p.runs.."     "..T("Battles won: ","Wygrane walki: ")..p.battles.."     "..T("Victories: ","Zwycięstwa: ")..p.wins.."     "..T("Endless record: ","Rekord Endless: ")..p.bestEndless,68,174,1144,"medium","white","center")
  UI.panel(48,242,380,374)
  UI.text(T("Classes","Klasy"),68,260,340,"heading","gold")
  for i,c in ipairs(C.classes) do UI.text(name(c).."  d"..c.die,68,305+(i-1)*34,244,"small",R.unlocked(c,p) and "white" or "muted");UI.text(R.unlocked(c,p) and T("Ready","Dostępna") or T("Locked","Zablok."),310,305+(i-1)*34,100,"tiny","muted","right") end
  UI.panel(448,242,380,374);UI.text(T("Guard dice","Kości obrony"),468,260,340,"heading","gold")
  for i,d in ipairs(C.defenseDice) do UI.text(name(d).."  |  "..(R.unlocked(d,p) and T("Ready","Dostępna") or T("Locked","Zablok.")),468,315+(i-1)*36,340,"small",R.unlocked(d,p) and "white" or "muted") end
  button(T("Achievements & skins","Osiągnięcia i skiny"),468,492,340,58,function() A:go("skins") end,"a",{primary=true,font="small"})
  UI.panel(848,242,384,374); UI.text(T("Equipment","Ekwipunek"),868,260,344,"heading","gold")
  UI.text(#C.cards..T(" cards  /  6 rarities"," kart  /  6 rzadkości"),868,315,344,"medium","white")
  UI.text(#C.trinkets..T(" bound trinkets"," trinkietów"),868,355,344,"medium","white")
  button(T("Card catalog","Katalog kart"),868,420,344,58,function() A:go("cardcatalog") end,"c",{font="small"})
  button(T("Trinkets","Trinkiety"),868,492,344,58,function() A:go("trinketcatalog") end,"t",{font="small"})
  button(T("Bestiary","Bestiariusz"),48,645,250,48,function() A.bestiaryPage=1;A:go("bestiary") end,"b",{font="small"})
  button(T("Run history","Historia runów"),315,645,250,48,function() A.historyPage=1;A:go("history") end,"h",{font="small"})
  back()
end
function S.skins()
  heading(T("Achievements & dice skins","Osiągnięcia i skiny kości"),T("Select an unlocked skin. Cosmetics never change the odds.","Wybierz odblokowany skin. Wygląd nie zmienia szans."))
  local selected=Achievements.skin(A.data).id
  local page=A.skinPage or 1
  for slot=1,6 do
    local i=(page-1)*6+slot;local skin=C.skins[i]
    if skin then
    local x=48+((slot-1)%3)*400;local y=145+math.floor((slot-1)/3)*232
    local unlocked=Achievements.unlocked(A.data.profile,skin)
    UI.panel(x,y,384,216,selected==skin.id and "raised" or "panel")
    if selected==skin.id then UI.rect(x,y,384,216,skin.color,"line") end
    Dice.draw(12,12,x+50,y+48,Dice.duration,skin.id,false,.65)
    UI.text(name(skin),x+94,y+20,274,"medium",skin.color)
    UI.text(skin.metric and T(skin.desc,skin.descPL) or T("Available from the start","Dostępny od początku"),x+16,y+100,352,"small","muted")
    if skin.metric then
      local progress=Achievements.metric(A.data.profile,skin.metric);UI.bar(x+16,y+136,352,8,math.min(progress,skin.goal),skin.goal,skin.color)
      UI.text(math.min(progress,skin.goal).."/"..skin.goal,x+16,y+146,352,"tiny","muted")
    end
    button(selected==skin.id and T("Equipped","Wybrany") or unlocked and T("Equip","Wybierz") or T("Locked","Zablokowany"),x+16,y+174,352,32,function()
      if Achievements.equip(A.data,skin.id) then save() end
    end,tostring(slot),{disabled=not unlocked or selected==skin.id,font="small"})
    end
  end
  button("‹",48,645,80,48,function() A.skinPage=math.max(1,page-1) end,nil,{disabled=page==1})
  UI.text(page.."/"..math.ceil(#C.skins/6),145,659,90,"small","muted","center")
  button("›",250,645,80,48,function() A.skinPage=math.min(math.ceil(#C.skins/6),page+1) end,nil,{disabled=page>=math.ceil(#C.skins/6)})
  back(nil,function() A:go("collection") end)
end
local labels={battle={"Battle","Walka"},multi={"Ambush","Zasadzka"},shop={"Shop","Sklep"},elite={"Mini-boss","Miniboss"},event={"Event","Wydarzenie"},rest={"Camp","Obóz"},boss={"Boss","Boss"},unknown={"?","?"},treasure={"Treasure","Skarb"}}
local colors={battle="blue",multi="red",shop="gold",elite="red",event="blue",rest="green",boss="gold",unknown="muted",treasure="gold"}
local function nodeLabel(kind) return T(labels[kind][1],labels[kind][2]) end
local function mapGeometry(r)
  local zoom=A.mapZoom or 1
  local step=1080/(#r.map.rows-1)*zoom
  local w=math.min(140,90*zoom)
  local extent=step*(#r.map.rows-1)+w
  local maxOffset=math.max(0,extent-1184)
  A.mapOffset=math.max(0,math.min(maxOffset,A.mapOffset or 0))
  return step,w,maxOffset
end
local function mapZoom(r,delta)
  A.mapZoom=math.max(1,math.min(2.4,(A.mapZoom or 1)+delta))
  local step,w,maxOffset=mapGeometry(r)
  A.mapOffset=math.max(0,math.min(maxOffset,step*math.max(0,r.map.row-1)-440))
end
function S.wheel(app,y)
  A=app
  if app.logOpen then app.logOffset=math.max(0,(app.logOffset or 0)+(y>0 and 3 or -3));return end
  if app.screen=="run" and app.data.run and app.data.run.screen=="map" and not app.inventory then
    mapZoom(app.data.run,y>0 and .2 or -.2)
  end
end
function S.map(r)
  local chapter=C.chapters[(r.chapter-1)%#C.chapters+1]
  V.bg("map_"..chapter.id,.62)
  runHeader(r,T("Chapter ","Rozdział ")..r.chapter,T(chapter.en,chapter.pl).."  /  "..name(Progress.difficulties[r.difficulty]).."  /  Seed "..r.seed)
  local key=r.chapter..":"..r.map.row
  if A.mapKey~=key then
    A.mapKey=key
    local step,w,maxOffset=mapGeometry(r)
    A.mapOffset=math.max(0,math.min(maxOffset,step*math.max(0,r.map.row-1)-440))
  end
  local step,w,maxOffset=mapGeometry(r);local h=65
  local function xy(row,lane) return 48+(row-1)*step-A.mapOffset,205+(lane-1)*79 end
  UI.text(T("Follow the paths. Gold = travelled route.","Wybierz połączenie. Złoty = przebyta trasa."),48,144,560,"small","muted")
  button("−",657,134,48,40,function() mapZoom(r,-.2) end,nil,{disabled=(A.mapZoom or 1)<=1})
  UI.text(math.floor((A.mapZoom or 1)*100+.5).."%",711,144,76,"small","gold","center")
  button("+",790,134,48,40,function() mapZoom(r,.2) end,nil,{disabled=(A.mapZoom or 1)>=2.4})
  button("‹",858,134,54,40,function() A.mapOffset=math.max(0,A.mapOffset-200) end,nil,{disabled=A.mapOffset<=0})
  button("›",920,134,54,40,function() A.mapOffset=math.min(maxOffset,A.mapOffset+200) end,nil,{disabled=A.mapOffset>=maxOffset})
  UI.text(#r.map.route.." / "..#r.map.rows,990,144,240,"small","muted","right")
  UI.panel(40,188,1200,410)
  V.image("assets/backgrounds/map_"..chapter.id..".png",42,190,1196,406,1,true,.56)
  UI.color("dark",.44);love.graphics.rectangle("fill",42,190,1196,406)
  UI.rect(40,188,1200,410,"border","line")
  local function line(x1,y1,x2,y2,c,t)
    if x2<48 or x1>1232 then return end
    if x1<48 and x2>x1 then y1=y1+(y2-y1)*(48-x1)/(x2-x1);x1=48 end
    if x2>1232 and x2>x1 then y2=y1+(y2-y1)*(1232-x1)/(x2-x1);x2=1232 end
    UI.line(x1,y1,x2,y2,c,t)
  end
  local routeEdges={}
  for i=1,#r.map.route-1 do local a,b=r.map.route[i],r.map.route[i+1];routeEdges[a.row..":"..a.lane..":"..b.row..":"..b.lane]=true end
  for row=1,#r.map.rows do for lane=1,5 do
    local n=r.map.rows[row][lane]
    if n then
      local x,y=xy(row,lane)
      for _,e in ipairs(n.next) do
        local x2,y2=xy(e.row,e.lane)
        local done=routeEdges[row..":"..lane..":"..e.row..":"..e.lane]
        local reachable=r.map.row==row and r.map.lane==lane
        line(x+w/2,y+h/2,x2+w/2,y2+h/2,"dark",done and 5 or 4)
        line(x+w/2,y+h/2,x2+w/2,y2+h/2,done and "gold" or reachable and "white" or e.row>row+1 and "blue" or {.55,.51,.49},done and 3 or reachable and 2 or 1.5)
      end
    end
  end end
  local optionKeys={}
  for i,e in ipairs(Map.options(r.map)) do optionKeys[e.row..":"..e.lane]=i end
  for row=1,#r.map.rows do for lane=1,5 do
    local n=r.map.rows[row][lane]
    if n then
      local x,y=xy(row,lane);local idx=optionKeys[row..":"..lane]
      if x>=47.9 and x+w<=1232.1 then
        local visited=r.map.path[row]==lane;local kind=Map.visible(r.map,row,lane)
        local hover=UI.hit(x,y,w,h,function() if R.chooseNode(r,row,lane,A.data.profile) then refresh() end end,idx and tostring(idx) or nil,not idx)
        local tone=visited and "gold" or colors[kind]
        UI.panel(x,y,w,h,(idx or visited) and "raised" or "panel")
        UI.rect(x,y,w,h,hover and "white" or (idx or visited or kind~="unknown") and tone or "border","line")
        local label=kind=="shop" and "$" or kind=="elite" and "Mini" or nodeLabel(kind)
        if kind=="unknown" then
          UI.text("?",x+3,y+8,w-6,"heading",idx and "white" or tone,"center")
        else
          V.icon("map_"..kind,x+(w-30)/2,y+5,30,30,tone)
          UI.text(label,x+3,y+36,w-6,"tiny",idx and "white" or tone,"center")
        end
        if visited or idx then UI.text(visited and "✓" or tostring(idx),x+4,y+49,w-8,"tiny",visited and "gold" or "white","right") end
      end
    end
  end end
  UI.text(T("? unknown   $ shop   Mini miniboss   Boss chapter boss   Blue links = shortcuts","? ukryte   $ sklep   Mini miniboss   Boss rozdziału   Niebieskie ścieżki = skróty"),48,609,1184,"tiny","muted")
  runBack()
end
local function enemyName(eid)
  for _,chapter in ipairs(C.chapters) do
    for _,e in ipairs(chapter.normal) do if e.id==eid then return name(e) end end
    if chapter.elite.id==eid then return name(chapter.elite) end
    if chapter.boss.id==eid then return name(chapter.boss) end
  end
  return eid==C.final.id and name(C.final) or eid
end
local function rarity(card)
  return ({common=T("Common","Zwykła"),uncommon=T("Uncommon","Niezwykła"),rare=T("Rare","Rzadka"),epic=T("Epic","Epicka"),legendary=T("Legendary","Legendarna"),mythic=T("Mythic","Mityczna")})[card.tier]
end
local function tierColor(card) return ({common="muted",uncommon="green",rare="blue",epic={.76,.49,.95},legendary="gold",mythic={.97,.30,.48}})[card.tier] end
local function statusName(id)
  return ({poison=T("Poison","Trucizna"),burn=T("Burn","Podpalenie"),bleed=T("Bleed","Krwawienie"),lifesteal=T("Lifesteal","Kradzież życia"),stun=T("Stun","Ogłuszenie"),weakness=T("Weakness","Osłabienie"),freeze=T("Freeze","Zamrożenie"),vulnerability=T("Vulnerability","Podatność")})[id] or id
end
local function effectText(effect,amount)
  if effect=="poison" then return statusName(effect).." "..amount.." × 3" end
  if effect=="burn" then return statusName(effect).." "..amount.." × 2" end
  if effect=="bleed" then return statusName(effect).." "..amount..T(" × 2 actions"," × 2 akcje") end
  if effect=="lifesteal" then return statusName(effect)..T(" up to "," do ")..amount.." HP" end
  if effect=="poisonAmp" then return T("Poison synergy +","Synergia trucizny +")..amount end
  if effect=="burnAmp" then return T("Burn synergy +","Synergia podpalenia +")..amount end
  if effect=="bleedAmp" then return T("Bleed synergy +","Synergia krwawienia +")..amount end
  if effect=="guardstrike" then return T("Guard → damage up to ","Osłona → obr. do ")..amount end
  if effect=="special" then return T("Max roll: +","Maks. rzut: +")..amount..T(" damage"," obr.") end
  local labels={damage=T("damage","obrażeń"),pierce=T("piercing damage","obrażeń przebijających"),guard=T("guard","osłony"),heal=T("healing","leczenia")}
  return "+"..amount.." "..labels[effect]
end
local function cardRule(card,p,compact)
  local rule=Cards.rule(card,p.die)
  return T("Roll ","Wynik ")..Cards.faces(rule).."  →  "..effectText(card.effect,rule.amount)..(card.reroll and not compact and T(" · +1 reroll once/fight"," · +1 przerzut raz/walkę") or "")
end

local function trinketRule(t)
  local labels={atk=T("attack","ataku"),def=T("guard","osłony"),power=T("special power","mocy specjalnej"),maxhp=T("max HP","maks. PŻ"),gold=T("gold per victory","złota po zwycięstwie"),xp=T("XP per victory","XP po zwycięstwie"),poisonBoost=T("poison potency","mocy trucizny"),burnBoost=T("burn potency","mocy podpalenia"),bleedBoost=T("bleed potency","mocy krwawienia"),lifestealBoost=T("lifesteal","kradzieży życia"),critGold=T("G on max roll (cap 18/battle)","G za maks. rzut (maks. 18/walkę)"),reroll=T("reroll per fight (cap 2)","przerzut na walkę (maks. 2)"),guardStrike=T("damage from guard","obr. z osłony"),specialGuard=T("guard on max roll","osłony przy maks. rzucie")}
  if t.stat=="revive" then return T("Once per run: revive with 30% HP","Raz na run: wskrzeszenie z 30% PŻ") end
  return "+"..t.amount.." "..labels[t.stat]..(t.cursed and ("  /  "..t.curseAmount.." "..labels[t.curseStat]) or "")
end
function S.cardcatalog()
  heading(T("Card catalog","Katalog kart"),T("Trigger ranges and actual potency depend on the class die.","Zakres oczek i faktyczna moc zależą od kości klasy."))
  local tier=A.catalogTier or "common"
  for i,id in ipairs(Cards.order) do
    button(rarity({tier=id}),48+(i-1)*200,143,184,45,function() A.catalogTier=id;A.cardPage=1 end,tostring(i),{selected=id==tier,font="small"})
  end
  local list={} for _,c in ipairs(C.cards) do if c.tier==tier then list[#list+1]=c end end
  local page=math.min(A.cardPage or 1,math.ceil(#list/6))
  for slot=1,6 do local c=list[(page-1)*6+slot];if c then
    local x=48+((slot-1)%3)*400;local y=211+math.floor((slot-1)/3)*177
    local locked=not R.unlocked(c,A.data.profile)
    UI.panel(x,y,384,164,"cardpanel");V.rarityFrame(x,y,384,164,c.tier,tierColor(c));UI.art("assets/cards/"..c.id..".png",x+9,y+10,86,114,locked and "muted" or tierColor(c))
    UI.text(name(c),x+102,y+15,270,"medium",locked and "muted" or tierColor(c))
    UI.text(effectText(c.effect,c.amount),x+102,y+62,270,"small")
    UI.text(c.cost.." G",x+102,y+96,270,"small","gold")
    local req=c.unlock and Progress.requirements[c.unlock]
    UI.text(locked and req and T(req[1],req[2]) or rarity(c),x+12,y+132,350,"tiny",locked and "red" or "muted")
  end end
  UI.text(T("Synergy cards enhance new status applications or activate when that status is already on the target.","Karty synergii wzmacniają nową aplikację statusu lub działają, jeśli cel już ma ten status."),48,570,1184,"tiny","muted")
  UI.text(T("Poison: 3 turns • Burn: 2 turns • Bleed: after 2 enemy attacks • Lifesteal: direct damage","Trucizna: 3 tury • Podpalenie: 2 tury • Krwawienie: po 2 atakach • Kradzież życia: obr. bezpośrednie"),48,592,1184,"tiny","muted")
  button("‹",48,645,80,48,function() A.cardPage=math.max(1,page-1) end,nil,{disabled=page==1})
  UI.text(page.."/"..math.ceil(#list/6),145,659,90,"small","muted","center")
  button("›",250,645,80,48,function() A.cardPage=math.min(math.ceil(#list/6),page+1) end,nil,{disabled=page>=math.ceil(#list/6)})
  back(nil,function() A:go("collection") end)
end
function S.trinketcatalog()
  heading(T("Trinkets","Trinkiety"),T("Bound for the run; only a purification event may remove one.","Wiązane na cały run; usunięcie tylko w wydarzeniu oczyszczenia."))
  local page=A.trinketPage or 1
  for slot=1,12 do
    local t=C.trinkets[(page-1)*12+slot]
    if t then
      local x=48+((slot-1)%3)*400;local y=140+math.floor((slot-1)/3)*118
      local locked=not R.unlocked(t,A.data.profile)
      local tone=locked and "muted" or t.cursed and "red" or "gold"
      UI.panel(x,y,384,110,"trinket");UI.rect(x,y,384,110,tone,"line");UI.art("assets/trinkets/"..t.id..".png",x+8,y+12,55,60,tone)
      UI.text(name(t)..(t.cursed and T(" • Cursed"," • Klątwa") or ""),x+66,y+6,310,"small",tone)
      UI.text(trinketRule(t),x+66,y+30,310,"tiny","white")
      local req=t.unlock and Progress.requirements[t.unlock]
      UI.text(locked and req and T(req[1],req[2]) or t.cost.." G",x+66,y+79,310,"tiny",locked and "red" or "muted")
    end
  end
  button("‹",48,645,80,48,function() A.trinketPage=math.max(1,page-1) end,nil,{disabled=page==1})
  UI.text(page.."/"..math.ceil(#C.trinkets/12),145,659,90,"small","muted","center")
  button("›",250,645,80,48,function() A.trinketPage=math.min(math.ceil(#C.trinkets/12),page+1) end,nil,{disabled=page>=math.ceil(#C.trinkets/12)})
  back(nil,function() A:go("collection") end)
end
local function enemyEntries()
  local list={}
  for ch,c in ipairs(C.chapters) do
    for _,e in ipairs(c.normal) do list[#list+1]={enemy=e,chapter=ch,kind="battle"} end
    list[#list+1]={enemy=c.elite,chapter=ch,kind="elite"}
    list[#list+1]={enemy=c.boss,chapter=ch,kind="boss"}
  end
  list[#list+1]={enemy=C.final,chapter=3,kind="boss"}
  return list
end
local function enemyHint(e)
  local d=EC.types[e.id]
  return T("Max: ","Maks.: ")..name(d).." — "..T(d.desc,d.descPL)
end
function S.bestiary()
  local list=enemyEntries();local p=A.data.profile
  local seen=0;for _,it in ipairs(list) do if p.bestiary[it.enemy.id] then seen=seen+1 end end
  heading(T("Bestiary","Bestiariusz"),seen.."/"..#list..T(" discovered • base stats before scaling"," odkrytych • statystyki przed skalowaniem"))
  local page=A.bestiaryPage or 1
  for slot=1,8 do local item=list[(page-1)*8+slot];if item then
    local e=item.enemy;local rec=p.bestiary[e.id]
    local x=48+((slot-1)%2)*600;local y=140+math.floor((slot-1)/2)*120
    UI.panel(x,y,584,110)
    if rec then
      UI.art("assets/enemies/"..e.id..".png",x+8,y+8,78,94,"red")
      UI.text(name(e).." • "..T("Kills ","Pokonano ")..rec.kills,x+94,y+6,480,"medium","gold")
      UI.text("HP "..e.hp.."  |  d"..e.die.."  |  "..T("Armor ","Pancerz ")..e.armor.."  |  "..T("Seen ","Spotkano ")..rec.seen,x+94,y+38,480,"tiny","white")
      UI.text(enemyHint(e),x+94,y+64,480,"tiny","muted")
    else
      UI.text("?",x+8,y+19,78,"title","muted","center")
      UI.text(T("Undiscovered enemy","Nieodkryty przeciwnik"),x+94,y+17,480,"medium","muted")
      UI.text(T("Chapter ","Rozdział ")..item.chapter.." • "..nodeLabel(item.kind),x+94,y+58,480,"small","muted")
    end
  end end
  button("‹",48,645,80,48,function() A.bestiaryPage=1 end,nil,{disabled=page==1})
  UI.text(page.."/2",145,659,90,"small","muted","center")
  button("›",250,645,80,48,function() A.bestiaryPage=2 end,nil,{disabled=page==2})
  back(nil,function() A:go("collection") end)
end
local function outcomeText(o) return ({won=T("Victory","Zwycięstwo"),lost=T("Defeat","Porażka"),abandoned=T("Abandoned","Porzucono")})[o] end
function S.history()
  local list=A.data.profile.history
  heading(T("Run history","Historia runów"),T("Last 50 completed or abandoned runs • select for details","Ostatnie 50 zakończonych lub porzuconych runów • wybierz szczegóły"))
  local max=math.max(1,math.ceil(#list/6));local page=math.min(A.historyPage or 1,max)
  if #list==0 then UI.text(T("Complete a run to see its statistics here.","Ukończ run, aby zobaczyć jego statystyki."),100,260,1080,"heading","muted","center") end
  for i=1,6 do local index=(page-1)*6+i;local h=list[index];if h then
    local y=142+(i-1)*77
    local hover=UI.hit(48,y,1184,70,function() A.historyIndex=index;A:go("historydetail") end,tostring(i),false)
    UI.panel(48,y,1184,70,hover and "raised" or "panel")
    UI.text(outcomeText(h.outcome).."  •  "..name(C.find(C.classes,h.class)),62,y+8,410,"medium",h.outcome=="won" and "green" or h.outcome=="lost" and "red" or "muted")
    UI.text(h.mode.."  |  "..name(Progress.difficulties[h.difficulty] or Progress.difficulties[1]).."  |  Seed "..h.seed,62,y+40,410,"tiny","muted")
    UI.text(T("Chapter ","Rozdział ")..h.chapter.."  |  "..T("Wins ","Wygrane ")..h.wins.."  |  "..T("Level ","Poziom ")..h.level,502,y+19,680,"body","white")
  end end
  button("‹",48,645,80,48,function() A.historyPage=math.max(1,page-1) end,nil,{disabled=page==1})
  UI.text(page.."/"..max,145,659,90,"small","muted","center")
  button("›",250,645,80,48,function() A.historyPage=math.min(max,page+1) end,nil,{disabled=page==max})
  back(nil,function() A:go("collection") end)
end
function S.historydetail()
  local h=A.data.profile.history[A.historyIndex or 1]
  if not h then return S.history() end
  heading(outcomeText(h.outcome)..": "..name(C.find(C.classes,h.class)),h.mode.."  |  "..name(Progress.difficulties[h.difficulty]).."  |  Seed "..h.seed)
  UI.text(T("Rooms ","Pola ")..(h.rooms or 0).."  |  "..T("Battles ","Walki ")..h.wins.."  |  "..T("Turns ","Tury ")..(h.turns or 0).."  |  "..T("Damage ","Obrażenia ")..(h.damage or 0).."  |  "..T("Specials ","Specjalne ")..(h.specials or 0).."  |  G "..(h.gold or 0),48,145,1184,"body","gold")
  if h.enemy then UI.text(T("Last encounter: ","Ostatnie starcie: ")..enemyName(h.enemy),48,180,1184,"small","muted") end
  UI.panel(48,222,584,362,"cardpanel");UI.panel(648,222,584,362,"trinket")
  UI.text(T("Cards","Karty"),64,235,552,"heading","blue")
  UI.text(T("Trinkets","Trinkiety"),664,235,552,"heading","gold")
  for i,id in ipairs(h.cards) do local c=C.find(C.cards,id);if c then UI.text(name(c).."  •  "..rarity(c),64,288+(i-1)*42,552,"small",tierColor(c)) end end
  for i,id in ipairs(h.trinkets) do local t=C.find(C.trinkets,id);if t then UI.text(name(t).."  •  "..trinketRule(t),664,288+(i-1)*52,552,"small",t.cursed and "red" or "gold") end end
  button(T("Replay seed","Zagraj z tym seedem"),48,645,300,48,function()
    A.seedText=tostring(h.seed);A.mode=h.mode;A.difficulty=h.difficulty;A.classID=h.class;A:go("classselect")
  end,"r",{primary=true,font="small"})
  back(nil,function() A:go("history") end)
end
-- Result is a numbered mesh face. The small label is outside the die,
-- useful for the many tiny faces of a d100 and for accessibility.
local function trayRoll(biome,sides,value,x,y,elapsed,material,enemy,caption,scale)
  local scale=scale or 1
  Dice.tray(x,y+24*scale,284*scale,112*scale,biome)
  if value then
    local landed=Dice.draw(sides,value,x,y,elapsed or Dice.duration,material,enemy,scale)
    if landed then
      local accent=value==sides and "gold" or "white"
      UI.text("d"..sides.."  ·  "..value,x-145*scale,y+64*scale,290*scale,"small",accent,"center")
      if value==sides then
        V.sparks(x,y,(A.visualTime or 0)%.8,.8,"gold",9,false)
      end
    else UI.text(caption or "d"..sides,x-140*scale,y+64*scale,280*scale,"tiny","muted","center") end
  else UI.text(caption or "d"..sides,x-140*scale,y+64*scale,280*scale,"tiny","muted","center") end
end
local function animate(kind,duration,after)
  A:animate(kind,duration,after)
end
local function logText(log)
  local a=log.args
  if log.key=="turn" then return T("Turn ","Tura ")..a[1]
  elseif log.key=="hit" then return T("Hit ","Trafienie: ")..enemyName(a[1]).."  −"..a[2].." HP"
  elseif log.key=="enemyHit" then return enemyName(a[1])..T(" attacks: "," atakuje: ")..a[2]..T(" damage, "," obrażeń, ")..a[3]..T(" blocked"," zablokowano")
  elseif log.key=="special" then return T("SPECIAL: ","SPECJALNY: ")..T(C.find(C.classes,a[1]).skill,C.find(C.classes,a[1]).skillPL)
  elseif log.key=="card" then return name(C.find(C.cards,a[1])).." → "..effectText(a[3],a[2])
  elseif log.key=="statusApply" then return enemyName(a[1]).." • "..statusName(a[2]).." "..a[3]
  elseif log.key=="statusHit" then return enemyName(a[1]).." • "..statusName(a[2])..": "..a[3]..T(" damage"," obrażeń")
  elseif log.key=="bossPhase" then return enemyName(a[1])..T(" enters phase "," przechodzi w fazę ")..a[2]
  elseif log.key=="summon" then return T("Summoned: ","Przywołano: ")..enemyName(a[1])
  elseif log.key=="playerBurn" then return T("You burn for ","Podpalenie: ")..a[1].." HP"
  elseif log.key=="revive" then return T("Phoenix Feather saved you!","Pióro feniksa uratowało Cię!")
  end
  if log.key=="rerollGrant" then return T("Bonus reroll available (max 2 per fight)","Dodatkowy przerzut (maks. 2 na walkę)") elseif log.key=="interrupt" then return enemyName(a[1])..T(" interrupted!"," przerwany!") elseif log.key=="charge" then return enemyName(a[1])..T(" charges an attack"," ładuje atak") elseif log.key=="fortify" then return enemyName(a[1])..T(" gains armor "," zyskuje pancerz ")..a[2] elseif log.key=="enemyHeal" then return enemyName(a[1])..T(" heals "," leczy ")..a[2] elseif log.key=="stunned" then return enemyName(a[1])..T(" is stunned"," ogłuszony") end
  if log.key=="enemyRoll" then return enemyName(a[1]).." · d"..a[3].." → "..a[2]
  elseif log.key=="enemySpecial" then return enemyName(a[1]).." · "..name(EC.types[a[1]]).."!"
  elseif log.key=="enemyCard" then return enemyName(a[1]).." · "..name(EC.cards[a[2]])
  elseif log.key=="break" or log.key=="broken" then return enemyName(a[1])..T(" stagger broken!"," — przełamanie!")
  elseif log.key=="perfect" then return T(Actions.reactions[a[1]][1],Actions.reactions[a[1]][2]).."!"
  elseif log.key=="counter" then return T("Counter: ","Kontra: ")..enemyName(a[1]).." −"..a[2]
  elseif log.key=="variety" then return T("Variety bonus · momentum ","Premia za różnorodność · impet ")..a[1]
  elseif log.key=="momentum" then return T("Momentum: +1 energy","Impet: +1 energii")
  elseif log.key=="allyGuard" then return enemyName(a[1])..T(" shields "," osłania ")..enemyName(a[2]).." +"..a[3]
  elseif log.key=="allyHeal" then return enemyName(a[1])..T(" heals "," leczy ")..enemyName(a[2]).." +"..a[3]
  elseif log.key=="allyBuff" then return enemyName(a[1])..T(" empowers "," wzmacnia ")..enemyName(a[2]).." +"..a[3] end
  return log.key
end
local function actionDesc(a)
  local d={string.format("%d%% ATK",math.floor(a.mult*100+.5)),string.format("%+d %s",a.guard,T("guard","osł."))}
  for _,id in ipairs(Status.all) do if a[id] then d[#d+1]=statusName(id).." "..a[id] end end
  if a.family=="break" then d[#d+1]=T("half armor · high stagger","połowa pancerza · duże przełamanie") elseif a.family=="defend" then d[#d+1]=T("high roll: perfect guard","wysoki rzut: perfekcyjna obrona") end
  if a.interrupt then d[#d+1]=T("interrupt","przerwanie") end
  if a.reroll then d[#d+1]=T("+1 reroll once/fight","+1 przerzut raz/walkę") end
  for _,k in ipairs({"heal","lifesteal","pierce","splash","summon"}) do if a[k] then d[#d+1]=({heal=T("heal","leczenie"),lifesteal=T("drain","kradzież"),pierce=T("pierce","przebicie"),splash=T("splash","obszar"),summon=T("servant","sługa")})[k].." "..a[k] end end
  return table.concat(d," · ")
end
local function speedButton(x,y,w)
  button("×"..(A.data.settings.speed or 1),x,y,w,42,function()
    local s=A.data.settings.speed;A.data.settings.speed=s==1 and 1.5 or s==1.5 and 2 or 1;save()
  end,nil,{font="small"})
end
local function tooltip(x,y,w,h,title,desc)
  local mx,my=UI.coords(love.mouse.getPosition())
  if mx>=x and mx<=x+w and my>=y and my<=y+h then
    A.tip={x=math.max(12,math.min(863,mx+12)),y=math.max(12,math.min(490,my-222)),title=title,desc=desc}
  end
end
local function showTip()
  local t=A.tip;if not t then return end
  UI.panel(t.x,t.y,395,218,"raised");UI.rect(t.x,t.y,395,218,"gold","line")
  UI.text(t.title,t.x+11,t.y+8,373,"small","gold")
  UI.text(t.desc,t.x+11,t.y+36,373,"tiny","white")
end
local function familyName(a)
  return ({attack=T("ATTACK","ATAK"),defend=T("DEFEND","OBRONA"),["break"]=T("BREAK","PRZEŁAMANIE"),skill=T("SKILL","UMIEJĘTNOŚĆ")})[Actions.family(a)]
end
local function enemyCardText(id,e)
  local c=EC.cards[id];if not c then return "" end
  local fx=({damage=T("damage on attack","obr. w ataku"),armor=T("next armor","pancerz w kolejnej turze"),heal=T("healing","leczenie")})[c.effect]
  return name(c).." ["..EC.cardRange(c,e.die).."]: +"..c.amount.." "..fx
end
local function enemyDetails(e)
  local d=EC.types[e.id];local text="d"..e.die.." · "..T("Max: ","Maks.: ")..name(d).." — "..T(d.desc,d.descPL)
  for _,id in ipairs(e.cards or {}) do text=text.."\n"..enemyCardText(id,e) end
  if e.enrage and e.enrage>0 then text=text.."\n"..T("Enraged +","Furia +")..e.enrage end
  return text
end
local function intentText(e,i)
  local k=e.intentKind
  if e.hp<=0 then return T("Defeated","Pokonany") end
  if e.broken then return T("Broken • skips","Przełamany • pomija") end
  if e.status.stun then return T("Stunned","Ogłuszony") end
  if k=="wait" then return T("Wait","Czeka") end
  local lo,hi=B.enemyRange(e);local range=lo==hi and tostring(lo) or lo.."–"..hi
  local target=e.intentTarget and e.intentTarget~=i and (" → F"..e.intentTarget) or ""
  if k=="charge" then return T("Charge","Ładowanie")
  elseif k=="guard" then return T("Armor +","Panc. +")..range..target
  elseif k=="heal" then return T("Heal +","Lecz +")..range..target
  elseif k=="buff" then return T("Buff +","Wzmoc. +")..range..target end
  return (k=="heavy" and T("Heavy","Silny") or k=="special" and T("Special","Specjalny") or T("Attack","Atak")).." "..range
end
local function passiveText(b,p)
  local s=b.state;local id=p.class
  local v=id=="rogue" and ("Combo "..s.combo.."/3") or id=="barb" and (T("Rage ","Furia ")..s.rage.."/4") or id=="monk" and (T("Focus ","Skupienie ")..s.focus.."/4") or id=="necromancer" and (T("Souls ","Dusze ")..s.souls.."/4 · "..T("Servant ","Sługa ")..s.servant) or id=="ranger" and (T("Mark ","Znamię ")..(s.mark or "—")) or id=="warrior" and T("Riposte","Riposta") or id=="paladin" and T("Radiance","Blask") or T("Mana","Mana")
  return v
end
function S.battle(r,readonly)
  local b,p=r.battle,r.player
  if not b then return end
  local g=love.graphics
  local anim=A.anim;local combat=anim and anim.kind=="combat"
  local old=combat and anim.before or b
  local oldp=combat and anim.playerBefore or p
  local stage,_,t=Replay.current(combat and anim or nil);t=t or 0
  local playerStage=stage and stage.kind=="player"
  local active=stage and stage.event
  local enemyRolling=active and active.roll and t<Replay.rollDuration
  local enemyReveal=active and (not active.roll or t>=Replay.rollDuration)
  local impact=active and active.roll and t>=Replay.impactTime
  local rolling=anim and anim.kind=="dice"
  local last=b.last;local showHit=playerStage and t>=.20
  local view=b
  if playerStage then view=showHit and anim.replay.player or old
  elseif active then view=impact and active.after or (not active.roll and enemyReveal and active.after or active.before)
  elseif stage and stage.kind=="burn" then view=anim.replay.burn end
  local hp=combat and (view.hp or oldp.hp) or p.hp
  local viewGuard=view.guard or 0
  local ac=Actions.classes[p.class];local color=ac.color
  A.tip=nil
  local biome=b.kind=="final" and "final" or C.chapters[(r.chapter-1)%3+1].id
  V.arena(biome,A.visualTime or 0)
  UI.panel(0,0,1280,85,"dark");UI.line(0,84,1280,84,"gold",1)
  UI.text(name(class(p)).." · d"..p.die.." · Lv "..p.level,24,10,380,"medium","gold")
  UI.bar(24,44,260,15,hp,p.maxhp,"green")
  UI.text(hp.."/"..p.maxhp.." HP",294,40,130,"tiny","white")
  local cap=Actions.energyLimit(p.class);local energy=view.energy or b.energy
  UI.text(T("ENERGY ","ENERGIA ")..energy.."/"..cap,425,10,172,"tiny","muted")
  for i=1,cap do UI.rect(425+(i-1)*16,34,13,24,i<=energy and color or "panel") end
  UI.text(passiveText(view,p),600,12,270,"small","gold")
  UI.text(T("Turn ","Tura ")..old.turn.."  ·  "..T("Momentum ","Impet ")..(view.momentum or 0).."/3",600,42,270,"tiny","muted")
  tooltip(596,0,273,80,T("Class passive","Pasywna mechanika"),T(ac.passive[1],ac.passive[2]).."\n"..T("Perfect: ","Perfekcyjna: ")..T(Actions.reactions[p.class][3],Actions.reactions[p.class][4]))
  UI.text(T("TRINKETS","TRINKIETY"),885,8,355,"tiny","muted")
  for i=1,5 do
    local x=885+(i-1)*70;local tr=C.find(C.trinkets,p.trinkets[i])
    UI.panel(x,29,60,48,"trinket")
    if tr then UI.art("assets/trinkets/"..tr.id..".png",x+12,32,36,39,tr.cursed and "red" or "gold");tooltip(x,29,60,48,name(tr),trinketRule(tr))
    else UI.text("—",x,42,60,"small","muted","center") end
  end
  g.push()
  if showHit and t<.34 or impact and t<Replay.impactTime+.11 then g.translate(math.sin(t*90)*2.5,math.cos(t*75)*1.5) end
  local melee=({warrior=true,rogue=true,barb=true,monk=true,paladin=true})[p.class]
  local n0=#old.enemies;local tx=n0==1 and 1039 or n0==2 and (721+(old.target-1)*254+122) or (688+(old.target-1)*194+95)
  local defending=playerStage and last.family=="defend"
  local breaking=playerStage and last.family=="break"
  local lunge=playerStage and melee and not defending and math.sin(math.pi*math.min(1,t/.46))*math.max(80,tx-340) or 0
  local recoil=impact and (active.damage or 0)>0 and math.sin(math.pi*math.min(1,(t-Replay.impactTime)/.26))*-14 or 0
  if playerStage and (not melee or defending) then lunge=math.sin(math.pi*math.min(1,t/.48))*(defending and -12 or 32) end
  local hx=175+lunge+recoil
  local heroPose=hp<=0 and "death" or impact and (active.damage or 0)>0 and "hurt" or playerStage and last and last.special and "special" or defending and "defend" or playerStage and "attack" or "idle"
  V.shadow(hx,389,155,.70)
  V.sprite("characters",p.class,heroPose,hx-111,146,222,247,color,heroPose=="idle" and A.visualTime or math.min(.999,t/(playerStage and .48 or .72)),1,hp<=0 and .75 or 1)
  UI.color("dark",.84);g.rectangle("fill",44,392,262,24)
  UI.text(T("ATK ","ATK ")..(p.atk+Trinkets.bonus(p,"atk")).." · "..T("Guard ","Osłona ")..math.max(0,p.def+Trinkets.bonus(p,"def"))..(p.defDie>0 and (" + d"..p.defDie) or ""),45,395,260,"tiny","white","center")
  if view.playerBurn then V.badge("status_burn",45,94,176,28,T("Burn ","Podpalenie ")..view.playerBurn.amount.." × "..view.playerBurn.turns,"red") end
  if p.class=="necromancer" and view.state.servant>0 then V.sprite("characters","servant","idle",35,275,90,116,color,A.visualTime,1,.9) end
  local enemies=view.enemies
  local n=#enemies
  for i,e in ipairs(enemies) do
    local ww=n==1 and 310 or n==2 and 245 or 191
    local x=n==1 and 884 or n==2 and (721+(i-1)*254) or (688+(i-1)*194)
    local cx=x+ww/2
    local hit=showHit and anim.replay.hits[i] or 0
    local hx2=(hit>0 and t<.48) and (math.sin((t-.22)*60)*8+9) or 0
    if active and active.i==i and enemyReveal and active.roll and (active.kind=="attack" or active.kind=="special" or active.kind=="heavy") then hx2=hx2-math.sin(math.pi*math.min(1,(t-Replay.rollDuration)/.39))*(cx-340)*.85 end
    local hover=not readonly and UI.hit(x,100,ww,303,function() if B.selectTarget(b,i) then save() end end,"f"..i,e.hp<=0 or b.phase~="ready" or anim~=nil)
    UI.panel(x,92,ww,76,"panel")
    if active and active.i==i then UI.rect(x,92,ww,76,"red","line") elseif old.target==i and e.hp>0 or hover then UI.rect(x,92,ww,76,color,"line") end
    UI.text(name(e).." · d"..e.die..(e.isBoss and " · P"..(e.bossPhase or 1) or ""),x+3,95,ww-6,"tiny",e.hp>0 and "white" or "muted","center")
    V.icon("intent_"..(e.broken and "stun" or e.status.stun and "stun" or e.intentKind),x+7,111,21,21,"gold")
    UI.text(intentText(e,i),x+30,113,ww-35,"tiny",e.hp>0 and "gold" or "muted","center")
    UI.bar(x+9,133,ww-18,15,e.hp,e.maxhp,"red")
    UI.text(e.hp.."/"..e.maxhp.." HP · "..T("Armor ","Panc. ")..B.armor(e),x,134,ww,"micro","white","center")
    UI.bar(x+9,150,ww-18,15,e.exposed and 100 or (e.stagger or 0),100,e.exposed and "green" or "gold")
    local stLabel=e.exposed and T("EXPOSED","ODSŁONIĘTY") or T("Stagger ","Przełamanie ")..(e.stagger or 0).."%"
    UI.color("dark",.6);g.rectangle("fill",x+ww*.25,150,ww*.5,15)
    UI.text(stLabel,x,151,ww,"micro","white","center")
    local size=n==1 and (e.isBoss and 230 or 216) or n==2 and (e.isBoss and 224 or 205) or 174
    local pos= e.hp<=0 and "death" or hit>0 and t<.49 and "hurt" or active and active.i==i and enemyReveal and active.roll and (active.special and "special" or (active.kind=="guard" and "defend" or active.kind=="heal" and "heal" or active.kind=="buff" and "buff" or active.kind=="charge" and "charge" or "attack")) or "idle"
    if e.hp>0 or combat then
      V.shadow(cx+hx2,389,size*.63,e.hp>0 and .65 or .16)
      if e.isBoss and (e.bossPhase or 1)>1 then
        local phase=e.bossPhase;local tint=phase==3 and {.90,.52,1} or {.98,.41,.19}
        V.sparks(cx+hx2,300,(A.visualTime or 0)%1.3,1.3,tint,16,true)
      end
      V.sprite("enemies",e.id,pos,cx-size/2+hx2,391-size,size,size,e.hp>0 and "red" or "muted",pos=="idle" and A.visualTime or math.min(.999,t/(playerStage and .48 or .72)),e.bossPhase,e.hp>0 and 1 or .70)
    end
    if old.target==i and e.hp>0 then UI.color(color,.95);g.polygon("fill",cx-6,386,cx+6,386,cx,394) end
    if hit>0 and t<.63 then
      UI.text("−"..hit,cx-60,222-(t-.22)*105,120,"heading","gold","center")
      V.sparks(cx+hx2,277,t-.20,.29,color,18,true)
    end
    local val=e.lastRoll or "—"
    if active and active.i==i then val=enemyRolling and "…" or active.roll or "—" end
    UI.panel(cx-62,392,124,27,"raised")
    UI.art("assets/dice/enemies/d"..e.die..".png",cx-59,394,23,23,"red")
    UI.text("d"..e.die.." · "..val,cx-33,397,91,"tiny",active and active.i==i and "gold" or "white","center")
    tooltip(cx-63,392,126,29,name(e),enemyDetails(e).."\n"..T("Intent range before guard; last die face shown.","Zakres intencji przed blokiem; widoczny ostatni wynik."))
    local statuses={}
    for _,id in ipairs(Status.all) do local st=e.status[id];if st then statuses[#statuses+1]=statusName(id).." "..st.amount.."×"..st.turns end end
    if #statuses>0 then
      local count=0
      for _,id in ipairs(Status.all) do local st=e.status[id];if st and count<5 then
        local sx,sy=x+4,199+count*27;UI.panel(sx,sy,29,25,"panel");V.icon("status_"..id,sx+2,sy+2,19,19,"blue")
        UI.text(st.turns,sx+15,sy+7,13,"micro","white","center")
        count=count+1
      end end
      tooltip(x,198,34,136,T("Statuses","Statusy"),table.concat(statuses,"; ").." · "..T("Stun cancels action; Weakness −30% damage; Freeze −50%; Vulnerability +30% damage taken.","Stun pomija akcję; Weakness −30% obrażeń; Freeze −50%; Vulnerability +30% otrzymywanych."))
    end
    local bits={}
    if e.isBoss then bits[#bits+1]="P"..e.bossPhase end
    if e.enrage and e.enrage>0 then bits[#bits+1]=T("Rage +","Furia +")..e.enrage end
    if #(e.cards or {})>0 then bits[#bits+1]=T("Cards ","Karty ")..#e.cards end
    if #bits>0 then
      local bw=math.min(ww-10,174)
      UI.panel(x+5,171,bw,23,"panel")
      UI.text(table.concat(bits," · "),x+5,174,bw,"micro","gold","center")
      tooltip(x+5,171,bw,23,name(e),enemyDetails(e))
    end
  end
  local roll=rolling and b.roll or combat and last or b.roll or last
  local skin=Achievements.skin(A.data).id
  local trayX,trayY=505,268
  if active and active.roll then
    trayRoll(biome,active.die,active.roll,trayX,trayY,t,EC.materials[active.id] or "enemy",true,T("Enemy d","Wróg d")..active.die)
  elseif rolling and roll then
    local guard=not anim.reroll and p.defDie>0 and anim.t>=Dice.duration
    local elapsed=guard and anim.t-Dice.duration or anim.t
    trayRoll(biome,guard and p.defDie or p.die,guard and roll.defense or roll.attack,trayX,trayY,elapsed,guard and "guard" or skin,false,guard and T("Guard d","Obrona d")..p.defDie or T("Your d","Twoja d")..p.die)
    if guard then UI.text(T("Attack: ","Atak: ")..roll.attack,349,204,312,"tiny","gold","center") end
  elseif not active then
    trayRoll(biome,p.die,roll and roll.attack,trayX,trayY,Dice.duration,skin,false,T("Roll d","Rzuć d")..p.die)
    if p.defDie>0 and roll then UI.text(T("Guard: ","Obrona: ")..roll.defense,349,357,312,"tiny","blue","center") end
  else Dice.tray(trayX,trayY+24,284,112,biome) end
  if combat and active then
    local ex=trayX-38
    UI.text(enemyName(active.id),330,101,350,"medium","red","center")
    local label=enemyRolling and T("Enemy rolls","Rzut przeciwnika").." · d"..active.die or active.skip=="broken" and T("STAGGER BREAK!","PRZEŁAMANIE!") or active.skip=="stun" and T("STUNNED","OGŁUSZONY") or active.skip and T("Interrupted","Przerwany") or active.special and name(EC.types[active.id]).."!" or active.weak and T("Weak roll","Słaby rzut") or T("Enemy action","Akcja przeciwnika")
    UI.text(label,350,137,360,"medium",active.special and enemyReveal and "gold" or "white","center")
    if enemyReveal and active.roll then
      local details={}
      for _,id in ipairs(active.cards or {}) do details[#details+1]=name(EC.cards[id]) end
      if #details>0 then UI.text(table.concat(details," · "),339,165,351,"tiny","blue","center") end
      if active.special then
        local d=EC.types[active.id];UI.text(active.specialBuff and T("Special: next turn power +","Specjalny: siła w kolejnej turze +")..active.specialBuff or T(d.desc,d.descPL),330,188,350,"tiny","gold","center")
        UI.color("red",.5);g.circle("line",ex+38,273,40+(t-Replay.rollDuration)*40)
      end
      if impact then
        if active.damage and active.damage>0 then
          V.sparks(175,267,t-Replay.impactTime,.26,"red",17,true)
          local hitLabel="−"..active.damage
          if active.packets and #active.packets==2 then hitLabel="−"..active.packets[1].damage.." / −"..active.packets[2].damage end
          UI.text(hitLabel,78,207-(t-Replay.impactTime)*95,188,"heading","red","center")
        end
        if (active.blocked or 0)>0 then UI.text(T("BLOCK ","BLOK ")..active.blocked,80,265,185,"small","blue","center") end
        if (active.evaded or 0)>0 then UI.text(T("DODGE ","UNIK ")..active.evaded,84,290,180,"small","green","center") end
        if active.reaction then UI.text(T(Actions.reactions[p.class][1],Actions.reactions[p.class][2]).."!",62,146,224,"small","gold","center") end
        if (active.counter or 0)>0 then UI.text(T("Counter −","Kontra −")..active.counter,339,346,351,"small","gold","center") end
        if (active.selfHeal or 0)>0 then UI.text(T("Self heal +","Samoleczenie +")..active.selfHeal,339,369,351,"tiny","green","center") end
        if active.kind=="heal" then UI.text(T("Heal +","Leczenie +")..(active.heal or 0).." → F"..active.target,339,346,351,"small","green","center")
        elseif active.kind=="guard" then UI.text(T("Armor +","Pancerz +")..active.amount.." → F"..active.target,339,346,351,"small","blue","center")
        elseif active.kind=="buff" then UI.text(T("Buff +","Wzmocnienie +")..active.amount.." → F"..active.target,339,346,351,"small","gold","center")
        elseif active.kind=="charge" then UI.text(T("Charging!","Ładowanie!"),339,346,351,"small","gold","center") end
      end
    end
  elseif playerStage then
    local action=Actions.find(p,last.action)
    UI.text(action and name(action) or T("Your action","Twoja akcja"),350,111,330,"medium","gold","center")
    if defending and last.perfect then UI.text(T("PERFECT GUARD READY","PERFEKCYJNA OBRONA GOTOWA"),325,143,380,"small","blue","center") end
    if showHit and last.breakTarget then UI.text(T("STAGGER BREAK!","PRZEŁAMANIE!"),347,141,336,"medium","gold","center") end
    if showHit and last.variety then UI.text(T("Variety +1 ATK · +7 stagger","Różnorodność +1 ATK · +7 przełamania"),321,374,379,"tiny","green","center") end
  elseif rolling then UI.text(T("Your roll","Twój rzut"),350,111,330,"medium","gold","center")
  elseif stage and stage.kind=="burn" then UI.text(T("Burn −","Podpalenie −")..anim.replay.burnDamage,340,141,340,"medium","red","center") end
  if combat then V.badge("intent_guard",74,94,202,28,T("Guard remaining ","Pozostała osłona ")..viewGuard,"blue") end
  if not anim and b.phase=="ready" and b.selected then
    local key=tostring(b)..":"..b.turn..":"..b.target..":"..b.selected
    if A.previewKey~=key then
      A.previewKey=key;A.previewLow,A.previewHigh=B.actionRange(b,p,b.selected,b.target)
    end
    local lo,hi=A.previewLow,A.previewHigh;local selected=Actions.find(p,b.selected)
    if lo and hi then
      local function range(k) return lo[k]==hi[k] and tostring(lo[k]) or lo[k].."–"..hi[k] end
      UI.panel(320,96,350,104,"panel")
      UI.text(name(selected),332,118,326,"medium","gold","center")
      UI.text(T("Damage ","Obrażenia ")..range("damage").." · "..T("Guard ","Osłona ")..range("guard"),332,150,326,"small","white","center")
      UI.text(T("Stagger +","Przełamanie +")..range("stagger")..(b.lastFamily and b.lastFamily~=selected.family and T(" · Variety +"," · Różnorodność +") or ""),332,177,326,"tiny","gold","center")
      if selected.family=="defend" then UI.text(T("Perfect Guard on ","Perfekcyjna obrona przy ")..(math.floor(p.die*.75)+1).."–"..p.die,313,363,365,"tiny","blue","center") end
    end
  end
  if playerStage and t>=.09 and t<=.40 then
    local strength=math.max(0,1-math.abs(t-.22)/.18)
    UI.color(color,strength)
    if defending then
      UI.color("blue",strength*.9);g.setLineWidth(4);g.circle("line",hx,254,68+t*24);g.setLineWidth(1)
      UI.text("+"..last.guard,92,203,156,"heading","blue","center")
      V.sparks(hx,250,t-.09,.31,"blue",12,false)
    elseif breaking then
      UI.color("gold",strength);g.setLineWidth(5);g.line(tx-73,210,tx+44,302);g.line(tx-80,260,tx+45,220);g.setLineWidth(1)
      if showHit then UI.text("+"..(last.stagger or 0)..T(" stagger"," przeł."),tx-90,288,180,"small","gold","center") end
    elseif melee then
      local x=tx-24
      UI.color(color,strength*.60);g.setLineWidth(4);g.line(x-50,292,x+16,235,x+46,220);g.setLineWidth(1)
      if t>=.20 then V.sparks(tx,271,t-.20,.23,color,16,true) end
    else
      local x=220+(tx-220)*math.min(1,(t-.09)/.14)
      UI.color(color,strength*.78);g.circle("fill",x,264,9);g.setLineWidth(3);g.line(x-31,264,x,264);g.setLineWidth(1)
    end
  end
  if playerStage and last.special and t>=.12 and t<.58 then
    local a=math.min(1,(.58-t)*3)
    UI.color(color,a);g.setLineWidth(4);g.circle("line",544,271,45+t*95);g.setLineWidth(1)
    UI.text(T(class(p).skill,class(p).skillPL),308,170,380,"heading",color,"center")
    local id=p.class;local y=264
    UI.color(color,a);g.setLineWidth(4)
    if id=="warrior" then
      UI.color(color,a*.50);g.line(tx-88,y+65,tx+68,y-76);g.circle("line",tx,y,40+t*76)
    elseif id=="mage" then
      UI.color({1,.42,.18},a*.23);g.circle("fill",tx,y,22+t*46);UI.color({1,.42,.18},a);g.circle("line",tx,y,36+t*82)
    elseif id=="rogue" then
      g.line(tx-80,y-70,tx+80,y+70);g.line(tx-80,y+70,tx+80,y-70)
      UI.color(color,a*.52);g.line(tx-80,y-5,tx+90,y+8)
    elseif id=="barb" then
      for j=1,6 do local k=j*math.pi/3+t*12;g.line(tx+math.cos(k)*25,y+math.sin(k)*25,tx+math.cos(k)*100,y+math.sin(k)*100) end
    elseif id=="monk" then
      for j=1,3 do g.circle("line",tx,y,20+j*25+t*50) end
    elseif id=="paladin" then
      UI.color(color,a*.20);g.polygon("fill",tx-25,y-140,tx+25,y-140,tx+13,y+70,tx-13,y+70);UI.color(color,a)
      g.line(tx-74,y-20,tx+74,y-20)
    elseif id=="ranger" then
      for j=1,7 do local x=tx-115+j*27;g.line(x-50,y-105,x+18,y+32) end
    else
      for j=1,5 do local k=j*6.283/5+t*5;g.circle("fill",tx+math.cos(k)*76,y+math.sin(k)*52,10+t*18) end
      g.circle("line",tx,y,75)
    end
    g.setLineWidth(1)
    V.sparks(tx,y,t-.12,.46,color,24,true)
  end
  if active and enemyReveal and active.roll then
    local x=n==1 and 1039 or n==2 and (721+((active.target or active.i)-1)*254+122) or (688+((active.target or active.i)-1)*194+95)
    local fade=math.max(0,1-math.abs(t-Replay.impactTime)/.23)
    if active.kind=="guard" or active.kind=="heal" or active.kind=="buff" or active.kind=="charge" then
      local fx=active.kind=="heal" and "green" or active.kind=="guard" and "blue" or "gold"
      UI.color(fx,fade);g.setLineWidth(4);g.circle("line",x,272,32+55*(t-Replay.rollDuration));g.setLineWidth(1)
      if active.kind=="heal" then UI.line(x-16,272,x+16,272,fx,3);UI.line(x,256,x,288,fx,3) end
    else
      UI.color("red",fade);g.setLineWidth(active.kind=="heavy" and 7 or 4)
      g.line(105,309,238,218)
      if active.packets and #active.packets==2 then g.line(107,220,238,305) end
      g.setLineWidth(1)
      if impact and (active.blocked or 0)>0 then UI.color("blue",fade);g.setLineWidth(4);g.circle("line",hx,250,57);g.setLineWidth(1) end
    end
  end
  g.pop()
  if not readonly then
    UI.rect(0,421,1280,124,"dark")
    UI.text(combat and T("Resolving turn…","Rozgrywanie tury…") or T("Choose action · switch types for momentum","Wybierz akcję · zmieniaj typy, by budować impet"),24,425,735,"small","gold")
    local selected=Actions.find(p,b.selected);if selected then UI.text(familyName(selected),1000,427,255,"tiny","muted","right") end
    local list=Actions.list(p);local w=math.floor(1232/#list)-6
    for i,a in ipairs(list) do
      local x=24+(i-1)*(w+6);local cd=b.cooldowns[a.id] or 0
      local disabled=not B.canAction(b,p,a.id) or anim~=nil
      local hover=UI.hit(x,453,w,84,function() if B.selectAction(b,p,a.id) then save() end end,tostring(i),disabled)
      UI.panel(x,453,w,84,(b.selected==a.id or hover and not disabled) and "raised" or "panel")
      if b.selected==a.id then UI.rect(x,453,w,84,color,"line") end
      local familyColor=({attack="red",defend="blue",["break"]="gold",skill={.72,.54,.91}})[a.family]
      UI.rect(x,453,w,3,familyColor)
      V.icon("action_"..a.family,x+6,458,22,22,familyColor)
      UI.text(familyName(a),x+31,459,w-35,"micro",familyColor)
      UI.text("["..i.."] "..name(a),x+4,478,w-8,"tiny",disabled and "muted" or "white","center")
      UI.text(string.format("%d%% ATK · %+d %s",math.floor(a.mult*100+.5),a.guard,T("guard","osł.")),x+4,508,w-8,"micro","muted","center")
      UI.text(cd>0 and T("Wait ","Odnow. ")..cd.."t" or a.cost>0 and (T("Energy ","Energia ")..a.cost..(a.cd>0 and " · "..a.cd.."t CD" or "")) or T("+2 energy","+2 energii"),x+4,523,w-8,"micro",cd>0 and "red" or "gold","center")
      tooltip(x,453,w,84,name(a).." · "..familyName(a),actionDesc(a)..(a.cost>0 and (" · "..T("Energy ","Energia ")..a.cost) or "")..(a.cd>0 and ("\n"..T("Cooldown: ","Odnowienie: ")..a.cd..T(" turns after use"," tur po użyciu")) or ""))
    end
  end
  UI.rect(0,546,1280,174,"dark")
  local fired={}
  for _,c in ipairs((not rolling and (b.phase=="rolled" and B.plan(p,b.roll,b.enemies[b.roll.target],b) or last) or {}).triggered or {}) do fired[c.id]=true end
  for i=1,Cards.slots do
    local x=24+(i-1)*206;local c=C.find(C.cards,p.cards[i])
    UI.panel(x,555,197,72,c and "cardpanel" or "panel")
    if c then
      V.rarityFrame(x,555,197,72,c.tier,tierColor(c),fired[c.id])
      UI.art("assets/cards/"..c.id..".png",x+5,559,65,64,tierColor(c))
      UI.text(name(c),x+74,559,118,"tiny",tierColor(c))
      local rule=Cards.rule(c,p.die)
      local short={damage=T("DMG","OBR"),pierce=T("PIERCE","PRZEB."),guard=T("GUARD","OSŁ."),heal=T("HEAL","LECZ."),poison=T("POISON","TRUC."),burn=T("BURN","OGIEŃ"),bleed=T("BLEED","KRWAW."),lifesteal=T("DRAIN","DRENAŻ"),poisonAmp=T("TOXIN+","TRUC.+"),burnAmp=T("FIRE+","OGIEŃ+"),bleedAmp=T("BLEED+","KRWAW.+"),guardstrike=T("GUARD HIT","KONTRA"),special="MAX"}
      UI.text(T("Roll ","Rzut ")..Cards.faces(rule),x+74,590,116,"micro","white")
      UI.text("+"..rule.amount.." "..(short[c.effect] or c.effect),x+74,608,116,"micro","white")
      if fired[c.id] then UI.rect(x,555,197,72,"green","line") end
      tooltip(x,555,197,72,name(c).." · "..rarity(c),cardRule(c,p))
    else UI.text(T("Empty card slot","Pusty slot karty"),x,581,197,"tiny","muted","center") end
  end
  if readonly then return end
  local pending=b.phase=="rolled"
  local function commit()
    local oldB=U.copy(b);local oldP=U.copy(p)
    local ok,replay=R.commit(r,A.data.profile,true)
    if ok then refresh();animate("combat",Replay.duration(replay));if A.anim then A.anim.before=oldB;A.anim.playerBefore=oldP;A.anim.replay=replay;A.anim.stages=Replay.stages(replay) end end
  end
  button(pending and T("Keep [Space]","Zachowaj [Space]") or T("Roll [Space]","Rzuć [Space]"),24,645,225,48,function()
    if pending then commit()
    elseif R.beginRoll(r) then save();animate("dice",Dice.duration*(p.defDie>0 and 2 or 1),function() if b.rerolls==0 then commit() end end) end
  end,"space",{primary=true,disabled=anim~=nil or not (pending or b.selected),font="small"})
  button(T("Reroll [R]","Przerzut [R]").." ("..b.rerolls..")",260,645,174,48,function()
    if R.beginReroll(r) then save();animate("dice",Dice.duration,function() if b.rerolls==0 then commit() end end);if A.anim then A.anim.reroll=true end end
  end,"r",{disabled=not pending or b.rerolls<1 or anim~=nil,font="small"})
  button(T("Log [L]","Log [L]"),446,645,122,48,function() A.logOpen=not A.logOpen;A.logOffset=0;UI.buttons={} end,"l",{font="small"})
  speedButton(580,648,85)
  runBack()
  if pending and not anim then
    local plan=B.plan(p,b.roll,b.enemies[b.roll.target],b)
    UI.text(T("Preview: ","Podgląd: ")..B.damageAgainst(plan,b.enemies[b.roll.target]).." ATK · "..plan.guard..T(" guard · "," osł. · ")..plan.stagger..T(" stagger"," przeł."),295,392,390,"tiny","gold","center")
  end
  if A.logOpen then
    UI.buttons={};UI.panel(300,96,680,320,"raised")
    UI.text(T("Combat log","Historia walki"),320,106,580,"medium","gold")
    local off=math.min(A.logOffset or 0,math.max(0,#b.log-8))
    for j=1,8 do local item=b.log[#b.log-off-j+1];if item then UI.text(logText(item),322,144+(j-1)*26,640,"small","white") end end
    button("▲",810,363,62,38,function() A.logOffset=math.min(math.max(0,#b.log-8),off+8) end,nil,{font="small"})
    button("▼",878,363,62,38,function() A.logOffset=math.max(0,off-8) end,nil,{font="small"})
    button(T("Close [L]","Zamknij [L]"),320,363,170,38,function() A.logOpen=nil;UI.buttons={} end,"l",{font="small"})
  else showTip() end
end
local function replaceModal(r,id,action,cancel)
  UI.buttons={};UI.color("dark",.88);love.graphics.rectangle("fill",0,0,UI.W,UI.H)
  UI.panel(180,122,920,480,"raised")
  UI.text(T("Replace a card","Zastąp kartę"),205,145,870,"heading","gold","center")
  UI.text(T("Choose a card to discard for ","Wybierz kartę do odrzucenia za ")..name(C.find(C.cards,id)),205,196,870,"small","muted","center")
  for j,oldId in ipairs(r.player.cards) do
    local card=C.find(C.cards,oldId)
    local x=210+((j-1)%2)*435;local y=244+math.floor((j-1)/2)*93
    local hover=UI.hit(x,y,420,81,function() action(j) end,tostring(j),false)
    UI.panel(x,y,420,81,hover and "raised" or "panel")
    UI.rect(x,y,420,81,tierColor(card),"line")
    UI.text("["..j.."] "..name(card),x+12,y+10,396,"small",tierColor(card))
    UI.text(cardRule(card,r.player),x+12,y+42,396,"small","white")
  end
  button(T("Cancel","Anuluj"),510,543,260,44,cancel,"escape")
end
function S.shop(r)
  V.bg("shop",.66)
  local p=r.player
  runHeader(r,T("The merchant","Kupiec"),T("Cards: ","Karty: ")..#p.cards.."/"..Cards.slots.."   |   "..T("Trinkets: ","Trinkiety: ")..#p.trinkets.."/"..Trinkets.slots.."   |   "..T("Guard die: ","Kość obrony: ")..(p.defDie>0 and "d"..p.defDie or T("none","brak")))
  UI.panel(858,136,374,480,"panel")
  V.image("assets/events/merchant.png",866,144,358,358,1,true)
  UI.text(T("Wandering merchant","Wędrowny kupiec"),869,516,352,"medium","gold","center")
  UI.text(T("Cards • relics • supplies","Karty • relikty • zapasy"),869,550,352,"tiny","muted","center")
  for i,offer in ipairs(r.shop.offers) do
    local it=R.offerEntry(offer);local sold=r.shop.sold[i];local y=136+(i-1)*70
    local kind=offer.kind
    UI.panel(48,y,794,64,kind=="trinket" and "trinket" or kind=="card" and "cardpanel" or "panel")
    if kind=="trinket" then UI.rect(48,y,4,64,it.cursed and "red" or "gold") elseif kind=="card" then UI.rect(48,y,4,64,tierColor(it)) end
    local path=kind=="card" and "assets/cards/"..it.id..".png" or kind=="defense" and "assets/dice/d"..it.sides..".png" or kind=="pack" and "assets/packs/"..it.id..".png" or kind=="trinket" and "assets/trinkets/"..it.id..".png" or "assets/items/"..it.id..".png"
    UI.art(path,59,y+4,54,56,kind=="card" and tierColor(it) or "gold")
    UI.text(name(it),128,y+4,546,"body",kind=="card" and tierColor(it) or "white")
    local desc
    if kind=="card" then desc=rarity(it).."  |  "..cardRule(it,p)
    elseif kind=="defense" then desc=T("Automatic defense roll; replaces weaker die.","Automatyczny rzut obrony; zastępuje słabszą kość.")
    elseif kind=="pack" then desc=T("Open 3 different cards, choose exactly one.","Otwórz 3 różne karty i wybierz dokładnie jedną.")
    elseif kind=="trinket" then desc=(it.cursed and T("CURSED  |  ","KLĄTWA  |  ") or T("Bound trinket  |  ","Związany trinkiet  |  "))..trinketRule(it)
    else desc=T(it.desc,it.descPL) end
    UI.text(desc,128,y+30,542,"tiny","muted")
    button(sold and T("Sold","Sprzedane") or T("Buy ","Kup ")..it.cost.." G",686,y+10,145,44,function()
      if kind=="card" and #p.cards>=Cards.slots then A.replaceOffer=i;UI.focus=0;UI.buttons={}
      elseif R.buy(r,i,nil,A.data.profile) then
        refresh()
        if kind=="pack" then animate("pack",1.25) end
      end
    end,tostring(i),{disabled=not R.canBuy(r,i)})
  end
  button(T("Leave shop","Opuść sklep"),48,645,300,48,function() if R.leaveShop(r) then A.replaceOffer=nil;refresh() end end,"space",{primary=true})
  runBack()
  if A.replaceOffer then
    local i=A.replaceOffer;local offer=r.shop.offers[i]
    if not offer or not R.canBuy(r,i) then A.replaceOffer=nil;return end
    replaceModal(r,offer.id,function(j)
      if R.buy(r,i,j,A.data.profile) then A.replaceOffer=nil;refresh() end
    end,function() A.replaceOffer=nil;UI.focus=0;UI.buttons={} end)
  end
end
function S.pack(r)
  V.bg("shop",.73)
  runHeader(r,T("Opening card pack","Otwieranie paczki"),T("Three cards. Choose one; the rest are discarded.","Trzy karty. Wybierz jedną; pozostałe przepadają."))
  local anim=A.anim and A.anim.kind=="pack" and A.anim
  if anim and anim.t<.34 then
    UI.panel(370,160,540,435,"panel")
    V.packTear(510,230,260,260,math.max(0,(anim.t-.08)/.26))
    UI.text(T("Breaking the seal…","Łamanie pieczęci…"),390,522,500,"heading","gold","center")
    return
  end
  for i,id in ipairs(r.pack.choices) do
    local card=C.find(C.cards,id)
    local x=48+(i-1)*400;local y=174
    local revealAt=.38+(i-1)*.30
    local revealed=not anim or anim.t>=revealAt
    local widthScale=anim and math.max(.035,math.min(1,math.abs(anim.t-revealAt)/.12)) or 1
    love.graphics.push();love.graphics.translate(x+192,0);love.graphics.scale(widthScale,1);love.graphics.translate(-x-192,0)
    if revealed then
      local hover=UI.hit(x,y,384,420,function()
        if #r.player.cards>=Cards.slots then A.replacePack=i;UI.focus=0;UI.buttons={}
        elseif R.pickPack(r,i) then refresh() end
      end,tostring(i),anim~=nil)
      UI.panel(x,y,384,420,hover and "raised" or "panel")
      V.rarityFrame(x,y,384,420,card.tier,tierColor(card),true)
      UI.text(rarity(card),x+12,y+16,360,"small",tierColor(card),"center")
      V.image("assets/cards/"..id..".png",x+69,y+52,246,184,1,true)
      UI.text(name(card),x+14,y+250,356,"heading",tierColor(card),"center")
      UI.text(cardRule(card,r.player),x+16,y+309,352,"body","white","center")
      UI.text(T("Choose","Wybierz").." ["..i.."]",x+16,y+381,352,"medium","gold","center")
    else
      UI.panel(x,y,384,420,"raised");UI.rect(x,y,384,420,"gold","line")
      UI.art("assets/packs/sealed_pack.png",x+96,y+95,192,190,"gold")
      UI.text("?",x+16,y+320,352,"hero","gold","center")
    end
    love.graphics.pop()
  end
  runBack()
  if A.replacePack then
    local i=A.replacePack
    replaceModal(r,r.pack.choices[i],function(j)
      if R.pickPack(r,i,j) then A.replacePack=nil;refresh() end
    end,function() A.replacePack=nil;UI.focus=0;UI.buttons={} end)
  end
end
local function optionCards(title,sub,r,options)
  runHeader(r,title,sub)
  local w=math.floor((1184-(#options-1)*16)/#options)
  for i,o in ipairs(options) do
    local x=48+(i-1)*(w+16)
    local hover=UI.hit(x,218,w,280,o.fn,tostring(i),o.disabled)
    UI.panel(x,218,w,280,hover and "raised" or "panel"); if hover then UI.rect(x,218,w,280,"gold","line") end
    UI.text(o.title,x+20,249,w-40,"heading",o.disabled and "muted" or "gold","center")
    UI.text(o.desc,x+20,325,w-40,"body","muted","center")
    UI.text("["..i.."]",x+20,447,w-40,"medium","gold","center")
  end
  runBack()
end
function S.rest(r)
  optionCards(T("A quiet camp","Spokojny obóz"),T("Choose how to prepare for the next battle.","Wybierz sposób przygotowania do kolejnej walki."),r,{
    {title=T("Recover","Odpoczynek"),desc=T("Heal 45% of maximum HP.","Odnów 45% maksymalnych PŻ."),fn=function() if R.rest(r,1) then refresh() end end},
    {title=T("Fortify","Wzmocnienie"),desc=T("Gain 5 max HP and heal 5.","Zyskaj 5 maks. PŻ i odnów 5."),fn=function() if R.rest(r,2) then refresh() end end}
  })
end
local function eventText(o)
  local n=o.amount
  local texts={
    hurt=T("Lose ","Strać ")..n.." HP",
    heal=T("Recover ","Odnów ")..n.." HP",
    gold="+"..n.." G",
    losegold="−"..n.." G",
    atk=T("Gain ","Zyskaj ")..n..T(" attack"," ataku"),
    power=T("Gain ","Zyskaj ")..n..T(" special power"," mocy specjalnej"),
    trinket=T("Gain a random trinket (or 18 G if full)","Zyskaj trinkiet (lub 18 G przy pełnych slotach)"),
    remove=T("Remove one bound trinket (or heal 12 HP)","Usuń trinkiet (lub odnów 12 PŻ)"),
    reveal=T("Reveal up to ","Odkryj do ")..n..T(" map nodes"," pól mapy"),
    card=T("Random card (18 G if full)","Losowa karta (18 G przy pełnych slotach)"),
    swapcard=T("Swap a random card","Wymień losową kartę")
  }
  return texts[o.kind]
end
function S.event(r)
  local e=r.event;local def=C.find(C.events,e.id);local p=r.player
  local biome=C.chapters[(r.chapter-1)%3+1].id
  V.bg(biome,.68)
  local anim=A.anim and A.anim.kind=="event"
  runHeader(anim and A.anim.eventBefore or r,name(def),T(def.desc,def.descPL))
  UI.panel(48,146,405,465,"panel")
  V.image("assets/events/"..e.id..".png",57,155,387,387,1,true)
  UI.text(name(def),60,551,381,"medium","gold","center")
  if not e.roll or anim then
    local bands=Events.bounds(p.die)
    for i,band in ipairs(bands) do
      local x,y=474,147+(i-1)*102
      UI.panel(x,y,758,92,anim and A.anim.t>=Dice.land and e.band==i and "raised" or "panel");UI.text(band.first.."–"..band.last,x+14,y+26,140,"heading",i==1 and "red" or i==3 and "green" or "gold","center")
      UI.line(x+170,y+12,x+170,y+80,"border")
      UI.text(eventText(def.outcomes[i]),x+186,y+28,550,"body","white")
    end
    trayRoll(biome,p.die,anim and e.roll or nil,855,471,anim and A.anim.t or Dice.duration,Achievements.skin(A.data).id,false,T("Roll d","Rzuć d")..p.die,.84)
    button(T("Roll d","Rzuć d")..p.die,632,555,440,60,function()
      local before={player=U.copy(r.player),gold=r.gold}
      if R.rollEvent(r,A.data.profile) then save();animate("event",Dice.duration);if A.anim then A.anim.eventBefore=before end end
    end,"space",{primary=true,disabled=anim~=nil})
    button(T("Leave without rolling","Odejdź bez rzutu"),48,645,320,48,function() if R.skipEvent(r) then refresh() end end,nil,{disabled=anim~=nil,font="small"})
  else
    trayRoll(biome,p.die,e.roll,855,471,Dice.duration,Achievements.skin(A.data).id,false,nil,.84)
    local message=eventText(e.outcome)
    if e.card then message=(e.oldCard and name(C.find(C.cards,e.oldCard)).." → " or T("You received: ","Otrzymano: "))..name(C.find(C.cards,e.card))
    elseif e.trinket then message=T("You received: ","Otrzymano: ")..name(C.find(C.trinkets,e.trinket))
    elseif e.outcome.kind=="remove" then message=T("Choose a trinket to release, or keep them all.","Wybierz trinkiet do usunięcia lub zachowaj wszystkie.") end
    UI.text(message,474,170,758,"heading","gold","center")
    if e.outcome.kind=="remove" then
      for i,id in ipairs(p.trinkets) do
        local t=C.find(C.trinkets,id)
        local x=474+((i-1)%2)*380;local y=230+math.floor((i-1)/2)*63
        button(name(t).."  |  "..trinketRule(t),x,y,372,54,function() if R.finishEvent(r,i) then refresh() end end,tostring(i),{font="small"})
      end
      button(T("Keep all","Zachowaj wszystkie"),632,555,440,60,function() if R.finishEvent(r,0) then refresh() end end,"space",{primary=true})
    else
      button(T("Continue","Kontynuuj"),632,555,440,60,function() if R.finishEvent(r) then refresh() end end,"space",{primary=true})
    end
  end
  runBack()
end
function S.reward(r)
  local q,p=r.reward,r.player
  S.battle(r,true);UI.buttons={}
  local sub="+"..(q.gold+(q.bonusGold or 0)).." G  ·  +"..q.xp.." XP"
  if q.kind=="boss" then sub=sub.."  ·  "..T("Full heal","Pełne leczenie") end
  if q.stage=="done" then
    UI.panel(360,100,560,90,"raised");UI.rect(360,100,560,90,"gold","line")
    UI.text(T("Victory","Zwycięstwo"),370,108,540,"heading","gold","center")
    UI.text(sub,370,151,540,"medium","white","center")
    UI.bar(384,181,512,4,math.max(0,1.15-(A.rewardClock or 0)),1.15,"gold")
    return
  end
  local g=love.graphics
  UI.color("dark",.73);g.rectangle("fill",0,89,1280,456)
  UI.panel(100,109,1080,426,"raised")
  local title=q.stage=="level" and T("Choose a stat upgrade","Wybierz ulepszenie statystyk") or q.stage=="skill" and T("Learn a class skill","Naucz się umiejętności") or q.drop=="trinket" and T("Choose a trinket","Wybierz trinkiet") or T("Choose a card","Wybierz kartę")
  UI.text(title,116,122,1048,"heading","gold","center")
  UI.text(sub,116,164,1048,"small","white","center")
  local options=q.stage=="level" and q.levelOptions or q.stage=="skill" and q.skillOptions or q.choices
  local tr=q.stage=="drop" and q.drop=="trinket"
  local w=320;local start=(1280-#options*(w+12)+12)/2
  for i,id in ipairs(options) do
    local x=start+(i-1)*(w+12);local v,desc,tone
    if q.stage=="level" then v=C.find(R.levelUpgrades,id);desc=T(v.desc,v.descPL);tone="gold"
    elseif q.stage=="skill" then v=Actions.learnEntry(p,id);desc=actionDesc(v).." · "..T("Energy ","Energia ")..v.cost..(v.cd>0 and (" · CD "..v.cd.."t") or "");tone=Actions.classes[p.class].color
    elseif tr then v=C.find(C.trinkets,id);desc=trinketRule(v);tone=v.cursed and "red" or "gold"
    else v=C.find(C.cards,id);desc=cardRule(v,p);tone=tierColor(v) end
    local hover=UI.hit(x,202,w,252,function()
      if q.stage=="level" then if R.pickLevel(r,i) then refresh() end
      elseif q.stage=="skill" then if R.pickSkill(r,i) then refresh() end
      elseif not tr and #p.cards>=Cards.slots then A.replaceReward=i;UI.buttons={}
      elseif R.pickReward(r,i) then refresh() end
    end,tostring(i),false)
    UI.panel(x,202,w,252,hover and "panel" or tr and "trinket" or "cardpanel")
    if q.stage=="drop" and not tr then V.rarityFrame(x,202,w,252,v.tier,tone) else UI.rect(x,202,w,252,tone,"line") end
    UI.art("assets/"..(tr and "trinkets" or q.stage=="drop" and "cards" or "ui").."/"..id..".png",x+115,213,90,90,tone)
    UI.text(name(v),x+12,309,w-24,"medium",tone,"center")
    UI.text(desc,x+12,351,w-24,"small","white","center")
    UI.text(T("Choose","Wybierz").." ["..i.."]",x,422,w,"small","gold","center")
  end
  if q.stage=="drop" then button(T("Skip","Pomiń"),520,474,240,40,function() if R.pickReward(r,0) then refresh() end end,"space",{font="small"}) end
  if A.replaceReward then local i=A.replaceReward;replaceModal(r,q.choices[i],function(j) if R.pickReward(r,i,j) then A.replaceReward=nil;refresh() end end,function() A.replaceReward=nil;UI.buttons={} end) end
end
function S.treasure(r)
  runHeader(r,T("Hidden treasure","Ukryty skarb"),T("You discovered an abandoned chest.","Odnaleziono porzuconą skrzynię."))
  UI.art("assets/ui/treasure.png",520,175,240,200,"gold")
  UI.text("+"..r.treasure.gold.." G",100,405,1080,"title","gold","center")
  button(T("Continue","Kontynuuj"),420,513,440,60,function() if R.finishTreasure(r) then refresh() end end,"space",{primary=true})
  runBack()
end
function S.final_gate(r)
  V.bg("final",.50)
  runHeader(r,T("The final gate","Brama finału"),T("All three chapter bosses have fallen.","Wszyscy trzej bossowie rozdziałów zostali pokonani."))
  UI.art("assets/enemies/fatebreaker.png",520,165,240,230,"red")
  UI.text(name(C.final),140,408,1000,"heading","gold","center")
  button(T("Face the final boss","Zmierz się z finałowym bossem"),390,485,500,66,function() if R.enterFinal(r,A.data.profile) then refresh() end end,"return",{primary=true})
  runBack()
end
function S.result(r)
  local won=r.outcome=="won"
  heading(won and T("Campaign complete","Kampania ukończona") or T("Run ended","Koniec rozgrywki"),T("Permanent unlocks have been saved.","Trwałe odblokowania zostały zapisane."))
  UI.text(won and T("The Fatebreaker has fallen.","Łamacz losu został pokonany.") or T("Your journey ends here.","Twoja wyprawa kończy się tutaj."),110,240,1060,"title",won and "gold" or "red","center")
  UI.text(T("Battles won: ","Wygrane walki: ")..r.wins.."   |   "..T("Chapter: ","Rozdział: ")..r.chapter.."   |   "..T("Level: ","Poziom: ")..r.player.level,110,330,1060,"medium","white","center")
  UI.text("Seed "..r.seed.."  |  "..name(Progress.difficulties[r.difficulty]),110,367,1060,"small","muted","center")
  button(T("Main menu","Menu główne"),420,440,440,65,goMenu,"return",{primary=true})
end
local function inventory(r)
  UI.buttons={};UI.color("dark",.9);love.graphics.rectangle("fill",0,0,UI.W,UI.H)
  UI.panel(88,86,1104,552,"raised")
  UI.text(T("Equipment","Ekwipunek"),112,106,1056,"heading","gold")
  UI.panel(108,150,520,378,"cardpanel")
  UI.panel(648,150,524,378,"trinket")
  UI.text(T("CARDS ","KARTY ")..#r.player.cards.."/"..Cards.slots,122,163,490,"medium","blue")
  UI.text(T("BOUND TRINKETS ","ZWIĄZANE TRINKIETY ")..#r.player.trinkets.."/"..Trinkets.slots,662,163,496,"medium","gold")
  for i=1,Cards.slots do
    local c=C.find(C.cards,r.player.cards[i]);local x=120+((i-1)%2)*250;local y=200+math.floor((i-1)/2)*105
    UI.panel(x,y,244,99,"cardpanel")
    if c then
      UI.rect(x,y,244,99,tierColor(c),"line")
      UI.art("assets/cards/"..c.id..".png",x+5,y+7,49,66,tierColor(c))
      UI.text(name(c),x+58,y+7,180,"small",tierColor(c))
      UI.text(cardRule(c,r.player),x+58,y+43,180,"tiny","white")
    else UI.text(T("Empty card slot","Pusty slot karty"),x+8,y+39,228,"small","muted","center") end
  end
  for i=1,Trinkets.slots do
    local t=C.find(C.trinkets,r.player.trinkets[i]);local y=200+(i-1)*64
    UI.panel(660,y,500,58,"trinket")
    if t then
      local tone=t.cursed and "red" or "gold"
      UI.rect(660,y,500,58,tone,"line")
      UI.art("assets/trinkets/"..t.id..".png",667,y+6,44,46,tone)
      UI.text(name(t)..(t.cursed and T(" • Cursed"," • Klątwa") or ""),720,y+3,430,"small",tone)
      UI.text(trinketRule(t)..(t.stat=="revive" and r.player.revived and T(" (used)"," (zużyte)") or ""),720,y+28,430,"tiny","white")
    else UI.text(T("Empty trinket slot","Pusty slot trinkietu"),674,y+18,480,"small","muted") end
  end
  UI.text(T("Trinkets cannot be replaced. Only purification can remove them.","Trinkietów nie można wymieniać. Usunięcie tylko przez oczyszczenie."),112,535,1056,"tiny","muted")
  button(T("Close","Zamknij"),480,565,320,48,function() A.inventory=nil;UI.focus=0;UI.buttons={} end,"escape")
end
function S.draw(app)
  A=app
  if A.screen~="run" and A.screen~="menu" then V.bg("menu",.82)
  elseif A.screen=="run" and A.data.run and not A.anim and ({rest=true,treasure=true,result=true})[A.data.run.screen] then
    V.bg(C.chapters[(A.data.run.chapter-1)%3+1].id,.67)
  end
  if A.screen=="run" and A.data.run then
    local r=A.data.run; local fn=A.anim and A.anim.kind=="combat" and S.battle or S[r.screen]; if fn then fn(r) end
  else local fn=S[A.screen]; if fn then fn() end end
  if A.inventory and A.screen=="run" and A.data.run then inventory(A.data.run) end
  if A.saveError then UI.text(T("Save failed — check disk space and permissions.","Błąd zapisu — sprawdź miejsce i uprawnienia."),40,696,1200,"tiny","red","center") end
end
return S
