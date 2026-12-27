local UI=require("game.ui.ui")
local C=require("game.data.content")
local R=require("game.core.run")
local B=require("game.core.battle")
local Map=require("game.core.map")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Events=require("game.core.events")
local Achievements=require("game.core.achievements")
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
  UI.background("menu")
  UI.text("DICED",64,146,590,"hero","gold")
  UI.text("FRONTLINES",64,217,640,"hero","white")
  UI.text(T("A tactical journey through a world ruled by chance.","Taktyczna wyprawa przez świat rządzony przez los."),68,309,570,"medium","muted")
  UI.line(68,380,606,380,"gold",2)
  UI.text("2.0  /  "..T("Prototype 0.4","Prototyp 0.4"),68,394,550,"small","muted")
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
    UI.art("assets/characters/"..c.id..".png",x+8,y+12,68,68,locked and "muted" or "gold")
    UI.text(name(c),x+84,y+13,190,"medium",locked and "muted" or "white")
    UI.text("HP "..c.hp.."  |  d"..c.die,x+84,y+45,190,"tiny","muted")
    UI.text(T(c.skill,c.skillPL),x+12,y+88,260,"small","gold")
    UI.text(T(c.desc,c.descPL),x+12,y+112,260,"tiny","muted")
    if locked then
      local req={chapter=T("Defeat a chapter boss","Pokonaj bossa rozdziału"),elite=T("Defeat a mini-boss","Pokonaj minibossa"),campaign=T("Win the campaign","Ukończ kampanię")}
      UI.text(req[c.unlock],x+12,y+157,260,"tiny","red")
    end
  end
  UI.text(T("Mode","Tryb"),48,553,150,"small","muted")
  button(T("Campaign","Kampania"),48,578,150,46,function() A.mode="campaign" end,nil,{selected=A.mode=="campaign",font="small"})
  button("Endless",206,578,145,46,function() A.mode="endless" end,nil,{selected=A.mode=="endless",font="small"})
  UI.text(T("Class die: d","Kość klasowa: d")..(C.find(C.classes,A.classID).die),380,560,470,"medium","gold")
  UI.text(T("Defense dice are optional shop items.","Kości obrony można znaleźć w sklepie."),380,594,470,"small","muted")
  button(T("Begin run","Rozpocznij"),870,570,362,54,function()
    local r=R.new(A.classID,A.mode,A.data.profile)
    if r then A.data.run=r; A:go("run"); save() end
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
  back()
end
function S.skins()
  heading(T("Achievements & dice skins","Osiągnięcia i skiny kości"),T("Select an unlocked skin. Cosmetics never change the odds.","Wybierz odblokowany skin. Wygląd nie zmienia szans."))
  local selected=Achievements.skin(A.data).id
  for i,skin in ipairs(C.skins) do
    local x=48+((i-1)%3)*400;local y=145+math.floor((i-1)/3)*232
    local unlocked=Achievements.unlocked(A.data.profile,skin)
    UI.panel(x,y,384,216,selected==skin.id and "raised" or "panel")
    if selected==skin.id then UI.rect(x,y,384,216,skin.color,"line") end
    UI.rect(x+16,y+18,64,64,skin.color,"line"); UI.text("12",x+16,y+27,64,"heading",skin.color,"center")
    UI.text(name(skin),x+94,y+20,274,"medium",skin.color)
    UI.text(skin.metric and T(skin.desc,skin.descPL) or T("Available from the start","Dostępny od początku"),x+16,y+100,352,"small","muted")
    if skin.metric then
      local progress=Achievements.metric(A.data.profile,skin.metric);UI.bar(x+16,y+136,352,8,math.min(progress,skin.goal),skin.goal,skin.color)
      UI.text(math.min(progress,skin.goal).."/"..skin.goal,x+16,y+146,352,"tiny","muted")
    end
    button(selected==skin.id and T("Equipped","Wybrany") or unlocked and T("Equip","Wybierz") or T("Locked","Zablokowany"),x+16,y+174,352,32,function()
      if Achievements.equip(A.data,skin.id) then save() end
    end,tostring(i),{disabled=not unlocked or selected==skin.id,font="small"})
  end
  back(nil,function() A:go("collection") end)
end
local labels={battle={"Battle","Walka"},multi={"Ambush","Zasadzka"},shop={"Shop","Sklep"},elite={"Mini-boss","Miniboss"},event={"Event","Wydarzenie"},rest={"Camp","Obóz"},boss={"Boss","Boss"},unknown={"?","?"},treasure={"Treasure","Skarb"}}
local colors={battle="blue",multi="red",shop="gold",elite="red",event="blue",rest="green",boss="gold",unknown="muted",treasure="gold"}
local function nodeLabel(kind) return T(labels[kind][1],labels[kind][2]) end
local function xy(row,lane) return 51+(row-1)*174,205+(lane-1)*140 end
function S.map(r)
  local chapter=C.chapters[(r.chapter-1)%#C.chapters+1]
  UI.background(chapter.id)
  runHeader(r,T("Chapter ","Rozdział ")..r.chapter,T(chapter.en,chapter.pl).."  /  "..(r.mode=="campaign" and T("Campaign","Kampania") or "Endless"))
  UI.text(T("Choose a connected location.","Wybierz połączoną lokację."),50,142,1180,"body","muted")
  for row=1,#r.map.rows-1 do for lane=1,3 do
    if r.map.rows[row][lane] then
      local x,y=xy(row,lane)
      for l=1,3 do if math.abs(lane-l)<=1 and r.map.rows[row+1][l] then
        local x2,y2=xy(row+1,l)
        local done=r.map.path[row]==lane and r.map.path[row+1]==l
        UI.line(x+76,y+43,x2+76,y2+43,done and "gold" or "border",done and 3 or 1)
      end end
    end
  end end
  for row=1,#r.map.rows do
    for lane=1,3 do
      local n=r.map.rows[row][lane]
      if n then
        local x,y=xy(row,lane)
        local available=Map.available(r.map,row,lane)
        local visited=r.map.path[row]==lane
        local kind=Map.visible(r.map,row,lane)
        local hover=UI.hit(x,y,152,88,function() if R.chooseNode(r,row,lane,A.data.profile) then refresh() end end,available and tostring(lane) or nil,not available)
        UI.panel(x,y,152,88,(available or visited) and "raised" or "panel")
        if available or visited then UI.rect(x,y,152,88,hover and "white" or (visited and "gold" or colors[kind]),"line") end
        UI.text(nodeLabel(kind),x+4,y+12,144,"medium",(available or visited) and "white" or "muted","center")
        UI.text(visited and T("Visited","Odwiedzone") or (available and T("Enter  [","Wejdź  [")..lane.."]" or "—"),x+4,y+53,144,"small",visited and "gold" or "muted","center")
      end
    end
  end
  UI.text(T("? = hidden encounter   |   One mini-boss per chapter","? = nieznane pole   |   Jeden miniboss na rozdział."),48,656,870,"small","muted")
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
  return ({poison=T("Poison","Trucizna"),burn=T("Burn","Podpalenie"),bleed=T("Bleed","Krwawienie"),lifesteal=T("Lifesteal","Kradzież życia")})[id] or id
end
local function effectText(effect,amount)
  if effect=="poison" then return statusName(effect).." "..amount.." × 3" end
  if effect=="burn" then return statusName(effect).." "..amount.." × 2" end
  if effect=="bleed" then return statusName(effect).." "..amount..T(" × 2 attacks"," × 2 ataki") end
  if effect=="lifesteal" then return statusName(effect)..T(" up to "," do ")..amount.." HP" end
  local labels={damage=T("damage","obrażeń"),pierce=T("piercing damage","obrażeń przebijających"),guard=T("guard","osłony"),heal=T("healing","leczenia")}
  return "+"..amount.." "..labels[effect]
end
local function cardRule(card,p)
  local rule=Cards.rule(card,p.die)
  return T("Roll ","Wynik ")..Cards.faces(rule).."  →  "..effectText(card.effect,rule.amount)
end

local function trinketRule(t)
  local labels={atk=T("attack","ataku"),def=T("guard","osłony"),power=T("special power","mocy specjalnej"),maxhp=T("max HP","maks. PŻ"),gold=T("gold per victory","złota po zwycięstwie"),xp=T("XP per victory","XP po zwycięstwie")}
  return "+"..t.amount.." "..labels[t.stat]..(t.cursed and ("  /  "..t.curseAmount.." "..labels[t.curseStat]) or "")
end
function S.cardcatalog()
  heading(T("Card catalog","Katalog kart"),T("Trigger ranges and actual potency depend on the class die.","Zakres oczek i faktyczna moc zależą od kości klasy."))
  local tier=A.catalogTier or "common"
  for i,id in ipairs(Cards.order) do
    button(rarity({tier=id}),48+(i-1)*200,143,184,45,function() A.catalogTier=id end,tostring(i),{selected=id==tier,font="small"})
  end
  local index=0
  for _,c in ipairs(C.cards) do if c.tier==tier then
    local x=48+(index%3)*400;local y=211+math.floor(index/3)*187;index=index+1
    UI.panel(x,y,384,171);UI.art("assets/cards/"..c.id..".png",x+10,y+12,82,82,tierColor(c))
    UI.text(name(c),x+102,y+15,270,"medium",tierColor(c))
    UI.text(effectText(c.effect,c.amount),x+102,y+57,270,"small")
    UI.text(c.cost.." G",x+102,y+97,270,"small","gold")
    UI.text(rarity(c),x+12,y+139,350,"tiny","muted")
  end end
  UI.text(T("Poison: 3 turns • Burn: 2 turns, both before counter • Bleed: after 2 enemy attacks","Trucizna: 3 tury • Podpalenie: 2 tury, oba przed kontrą • Krwawienie: po atakach wroga (2 razy)"),48,590,1184,"tiny","muted")
  UI.text(T("Lifesteal: heal up to the displayed amount, limited by actual direct damage.","Kradzież życia: leczenie do podanej wartości, ograniczone faktycznymi obrażeniami bezpośrednimi."),48,612,1184,"tiny","muted")
  back(nil,function() A:go("collection") end)
end
function S.trinketcatalog()
  heading(T("Trinkets","Trinkiety"),T("Bound for the run; only a purification event may remove one.","Wiązane na cały run; usunięcie tylko w wydarzeniu oczyszczenia."))
  for i,t in ipairs(C.trinkets) do
    local x=48+((i-1)%3)*400;local y=140+math.floor((i-1)/3)*95
    local tone=t.cursed and "red" or "gold"
    UI.panel(x,y,384,86,"trinket");UI.rect(x,y,384,86,tone,"line");UI.art("assets/trinkets/"..t.id..".png",x+8,y+12,55,60,tone)
    UI.text(name(t)..(t.cursed and T(" • Cursed"," • Klątwa") or ""),x+66,y+6,310,"small",tone)
    UI.text(trinketRule(t),x+66,y+29,310,"tiny","white")
    UI.text(t.cost.." G",x+66,y+66,310,"tiny","muted")
  end
  back(nil,function() A:go("collection") end)
end
local function dieDraw(sides,value,x,y,rolling,color)
  local skin=Achievements.skin(A.data)
  local path="assets/dice/skins/"..skin.id.."/d"..sides..".png"
  if not UI.image(path) then path="assets/dice/d"..sides..".png" end
  local g=love.graphics
  g.push();g.translate(x+38,y+34)
  if rolling then g.rotate((A.anim.t*8)%(math.pi*2)) end
  if UI.image(path) then UI.art(path,-37,-34,74,68,skin.color)
  else UI.rect(-33,-33,66,66,"raised");UI.rect(-33,-33,66,66,skin.color,"line") end
  g.pop()
  UI.text(value,x-15,y+9,106,"heading",color or skin.color,"center")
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
  end
  return log.key
end
function S.battle(r)
  local b,p=r.battle,r.player
  UI.background(b.kind=="final" and "final" or C.chapters[(r.chapter-1)%3+1].id)
  runHeader(r,b.kind=="final" and T("Final battle","Finałowa walka") or nodeLabel(b.kind),T("Turn ","Tura ")..b.turn.."   /   "..T("Choose a target, then roll your class die.","Wybierz cel, następnie rzuć kością klasową."))
  UI.panel(48,142,356,200)
  local anim=A.anim
  local attacking=anim and (anim.kind=="attack" or anim.kind=="roll_attack" or anim.kind=="reroll_attack")
  local actionTime=attacking and (anim.kind=="attack" and anim.t or math.max(0,anim.t-.55)) or 0
  local progress=attacking and math.min(1,actionTime/.36) or 0
  local counterProgress=attacking and math.max(0,math.min(1,(actionTime-.36)/.27)) or 0
  local survivors=attacking and B.counterTargets(b,p) or {}
  local countering=counterProgress>0 and next(survivors)~=nil
  local lunge=math.sin(math.pi*progress)*34
  local recoil=countering and math.sin(math.pi*counterProgress)*-9 or 0
  UI.art("assets/characters/"..p.class..".png",65+lunge+recoil,151,134,168,"gold")
  if countering and counterProgress>.28 and counterProgress<.65 then UI.color("red",.18);love.graphics.rectangle("fill",48,142,356,200,4,4) end
  UI.text(name(class(p)),205,164,190,"medium")
  UI.text(T("Attack: ","Atak: ")..(p.atk+Trinkets.bonus(p,"atk")).."\n"..T("Guard: ","Osłona: ")..math.max(0,p.def+Trinkets.bonus(p,"def")).."\n"..T("Skill: ","Moc: ")..math.max(0,p.power+Trinkets.bonus(p,"power")),205,202,190,"small","muted")
  UI.bar(205,294,178,11,p.hp,p.maxhp,"green")
  for i,e in ipairs(b.enemies) do
    local ww=#b.enemies==1 and 804 or 394; local x=428+(i-1)*410
    local hover=UI.hit(x,142,ww,200,function() if B.selectTarget(b,i) then save() end end,"f"..i,e.hp<=0 or b.phase~="ready")
    UI.panel(x,142,ww,200,b.target==i and "raised" or "panel")
    if b.target==i or hover then UI.rect(x,142,ww,200,"gold","line") end
    local shake=(i==b.target and progress>.25 and progress<.8) and math.sin(progress*65)*7 or 0
    if survivors[i] then shake=shake-math.sin(math.pi*counterProgress)*23 end
    UI.art("assets/enemies/"..e.id..".png",x+12+shake,150,132,174,"red")
    if i==b.target and progress>.35 and progress<.65 then UI.color("red",.20);love.graphics.rectangle("fill",x,142,ww,200,4,4) end
    UI.text(name(e),x+146,158,ww-158,"medium",e.hp>0 and "white" or "muted")
    UI.text(T("Incoming: ","Atak: ")..e.intent.."  |  "..T("Armor: ","Pancerz: ")..(e.armor+e.armorBonus),x+146,194,ww-158,"small",e.hp>0 and "red" or "muted")
    UI.bar(x+146,233,ww-166,14,e.hp,e.maxhp,"red")
    UI.text(e.hp.."/"..e.maxhp.." HP",x+146,254,ww-158,"tiny","muted")
    local traits={drain=T("Heals 2 on damage","Leczy 2 przy trafieniu"),burn=T("Extra damage every 3 turns","Dodatkowe obrażenia co 3 tury"),fortify=T("Extra armor every 2 turns","Dodatkowy pancerz co 2 tury"),fate=T("Extra damage every 2 turns","Dodatkowe obrażenia co 2 tury")}
    UI.text(e.hp<=0 and T("Defeated","Pokonany") or (traits[e.trait] or T("Select target [F","Wybierz cel [F")..i.."]"),x+146,280,ww-158,"tiny","muted")
    local active={}
    for _,id in ipairs({"poison","burn","bleed"}) do
      local st=e.status and e.status[id]
      if st and e.hp>0 then active[#active+1]=statusName(id).." "..st.amount.."×"..st.turns end
    end
    if #active>0 then UI.text(table.concat(active,"  |  "),x+146,306,ww-158,"tiny",{.79,.65,.95}) end
  end
  local prev=b.phase=="rolled" and b.roll or b.last
  local info=b.phase=="rolled" and B.plan(p,b.roll) or b.last
  local rolling=anim and (anim.kind=="roll" or anim.kind=="roll_attack" or anim.kind=="reroll_attack") and anim.t<.55
  if rolling then info=nil end
  UI.panel(48,357,356,146)
  UI.text(T("CLASS DIE","KOŚĆ KLASOWA").."  d"..p.die,60,366,176,"small","gold")
  UI.text(T("GUARD","OBRONA")..(p.defDie>0 and "  d"..p.defDie or ""),240,366,152,"small","muted")
  local v=rolling and (math.floor(anim.t*127)%p.die+1) or (prev and prev.attack or "—")
  local dv=p.defDie>0 and (rolling and (math.floor(anim.t*71)%p.defDie+1) or (prev and prev.defense or "—")) or "—"
  dieDraw(p.die,v,111,393,rolling)
  if p.defDie>0 then dieDraw(p.defDie,dv,281,393,rolling,"blue") else UI.text("—",240,406,152,"title","muted","center") end
  UI.text(info and info.special and T("SPECIAL!","SPECJALNY!") or (rolling and T("Rolling...","Rzut...") or prev and T("Result","Wynik") or T("Ready","Gotowa")),60,475,176,"tiny",info and info.special and "gold" or "muted","center")
  UI.text(p.defDie>0 and T("Extra block","Dodatkowy blok") or T("Not equipped","Brak kości"),240,475,152,"tiny","muted","center")
  UI.text(T("ACTIVE CARDS","AKTYWNE KARTY"),428,348,804,"small","muted")
  local fired={}
  for _,c in ipairs(info and info.triggered or {}) do fired[c.id]=true end
  for i=1,Cards.slots do
    local x=428+((i-1)%3)*270;local y=373+math.floor((i-1)/3)*54
    local card=C.find(C.cards,p.cards[i])
    UI.panel(x,y,264,50,card and "raised" or "panel")
    if card then
      UI.text(name(card),x+8,y+5,248,"small",tierColor(card))
      UI.text(cardRule(card,p),x+8,y+26,248,"tiny","white")
      if fired[card.id] then UI.rect(x,y,264,50,"green","line") end
    else UI.text(T("Empty slot","Puste miejsce"),x+8,y+15,248,"small","muted","center") end
  end
  UI.panel(428,484,804,56,"trinket")
  UI.text(T("TRINKETS","TRINKIETY").." "..#p.trinkets.."/5",437,487,145,"tiny","gold")
  UI.text(T("Passive","Pasywne"),437,509,145,"tiny","muted")
  for i=1,Trinkets.slots do
    local x=578+(i-1)*129;local t=C.find(C.trinkets,p.trinkets[i])
    UI.panel(x,489,124,46,"trinket")
    if t then
      local tone=t.cursed and "red" or "gold"
      UI.art("assets/trinkets/"..t.id..".png",x+4,495,28,30,tone)
      UI.text(name(t),x+34,493,86,"tiny",tone)
    else UI.text("—",x,503,124,"tiny","muted","center") end
  end
  UI.panel(48,548,922,76)
  if rolling then
    UI.text(T("Rolling the dice...","Rzucanie kością..."),62,557,895,"medium","gold")
  elseif b.phase=="rolled" and info then
    UI.text(T("Preview: ","Podgląd: ")..(info.damage+info.pierce)..T(" raw damage | "," obr. przed pancerzem | ")..info.guard..T(" guard | "," osłony | ")..info.heal..T(" healing"," leczenia"),62,554,895,"small","gold")
    local effects={}
    for _,id in ipairs({"poison","burn","bleed"}) do if info.status[id]>0 then effects[#effects+1]=effectText(id,info.status[id]) end end
    if info.lifesteal>0 then effects[#effects+1]=effectText("lifesteal",info.lifesteal) end
    if #effects>0 then UI.text(table.concat(effects,"  |  "),62,577,895,"tiny","white") end
    UI.text(T("Keep the result or use a reroll if available.","Zachowaj wynik lub użyj przerzutu, jeśli dostępny."),62,599,895,"tiny","muted")
  else
    if b.last then UI.text(T("Last turn: ","Ostatnia tura: ")..b.last.damage..T(" damage | "," obrażeń | ")..b.last.guard..T(" guard | "," osłony | ")..b.last.heal..T(" healed"," leczenia"),62,554,895,"small","white") end
    if #b.log>=2 then UI.text(logText(b.log[#b.log-1]),62,577,895,"tiny","muted") end
    UI.text(T(class(p).desc,class(p).descPL),62,599,895,"tiny","gold")
  end
  local pending=b.phase=="rolled"
  local function commit() if R.commit(r,A.data.profile) then refresh() end end
  button(pending and T("Keep & attack [Space]","Zachowaj i atakuj") or T("Roll & attack [Space]","Rzuć i atakuj"),990,548,242,76,function()
    if pending then animate("attack",.65,commit)
    elseif B.roll(b,p) then
      save()
      if b.rerolls>0 then animate("roll",.58) else animate("roll_attack",1.20,commit) end
    end
  end,"space",{primary=true,font="small",disabled=anim~=nil})
  button(T("Reroll [R]","Przerzut [R]").." ("..b.rerolls..")",48,645,195,48,function()
    if B.reroll(b,p) then save();animate("reroll_attack",1.20,commit) end
  end,"r",{disabled=not pending or b.rerolls<1 or anim~=nil,font="small"})
  UI.text(T("Select enemy with mouse or F1 / F2.","Wybierz przeciwnika myszą albo F1 / F2."),263,656,510,"tiny","muted")
  runBack()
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
  UI.background("shop")
  local p=r.player
  runHeader(r,T("The merchant","Kupiec"),T("Cards: ","Karty: ")..#p.cards.."/"..Cards.slots.."   |   "..T("Trinkets: ","Trinkiety: ")..#p.trinkets.."/"..Trinkets.slots.."   |   "..T("Guard die: ","Kość obrony: ")..(p.defDie>0 and "d"..p.defDie or T("none","brak")))
  for i,offer in ipairs(r.shop.offers) do
    local it=R.offerEntry(offer);local sold=r.shop.sold[i];local y=136+(i-1)*70
    local kind=offer.kind
    UI.panel(48,y,1184,64,kind=="trinket" and "trinket" or kind=="card" and "cardpanel" or "panel")
    if kind=="trinket" then UI.rect(48,y,4,64,it.cursed and "red" or "gold") elseif kind=="card" then UI.rect(48,y,4,64,tierColor(it)) end
    local path=kind=="card" and "assets/cards/"..it.id..".png" or kind=="defense" and "assets/dice/d"..it.sides..".png" or kind=="pack" and "assets/packs/"..it.id..".png" or kind=="trinket" and "assets/trinkets/"..it.id..".png" or "assets/items/"..it.id..".png"
    UI.art(path,59,y+4,54,56,kind=="card" and tierColor(it) or "gold")
    UI.text(name(it),128,y+5,790,"body",kind=="card" and tierColor(it) or "white")
    local desc
    if kind=="card" then desc=rarity(it).."  |  "..cardRule(it,p)
    elseif kind=="defense" then desc=T("Automatic defense roll; replaces weaker die.","Automatyczny rzut obrony; zastępuje słabszą kość.")
    elseif kind=="pack" then desc=T("Open 3 different cards, choose exactly one.","Otwórz 3 różne karty i wybierz dokładnie jedną.")
    elseif kind=="trinket" then desc=(it.cursed and T("CURSED  |  ","KLĄTWA  |  ") or T("Bound trinket  |  ","Związany trinkiet  |  "))..trinketRule(it)
    else desc=T(it.desc,it.descPL) end
    UI.text(desc,128,y+33,816,"tiny","muted")
    button(sold and T("Sold","Sprzedane") or T("Buy ","Kup ")..it.cost.." G",970,y+10,240,44,function()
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
  UI.background("shop")
  runHeader(r,T("Opening card pack","Otwieranie paczki"),T("Three cards. Choose one; the rest are discarded.","Trzy karty. Wybierz jedną; pozostałe przepadają."))
  local anim=A.anim and A.anim.kind=="pack" and A.anim
  for i,id in ipairs(r.pack.choices) do
    local card=C.find(C.cards,id)
    local x=48+(i-1)*400;local y=174
    local revealAt=.22+(i-1)*.34
    local revealed=not anim or anim.t>=revealAt
    local widthScale=anim and math.max(.035,math.min(1,math.abs(anim.t-revealAt)/.12)) or 1
    love.graphics.push();love.graphics.translate(x+192,0);love.graphics.scale(widthScale,1);love.graphics.translate(-x-192,0)
    if revealed then
      local hover=UI.hit(x,y,384,420,function()
        if #r.player.cards>=Cards.slots then A.replacePack=i;UI.focus=0;UI.buttons={}
        elseif R.pickPack(r,i) then refresh() end
      end,tostring(i),anim~=nil)
      UI.panel(x,y,384,420,hover and "raised" or "panel")
      UI.rect(x,y,384,420,tierColor(card),"line")
      UI.text(rarity(card),x+12,y+16,360,"small",tierColor(card),"center")
      UI.art("assets/cards/"..id..".png",x+88,y+53,208,175,tierColor(card))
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
    remove=T("Remove one bound trinket (or heal 12 HP)","Usuń trinkiet (lub odnów 12 PŻ)")
  }
  return texts[o.kind]
end
function S.event(r)
  local e=r.event;local def=C.find(C.events,e.id);local p=r.player
  runHeader(r,name(def),T(def.desc,def.descPL))
  local anim=A.anim and A.anim.kind=="event"
  if not e.roll or anim then
    local bands=Events.bounds(p.die)
    for i,band in ipairs(bands) do
      local x=48+(i-1)*400
      UI.panel(x,180,384,220);UI.text(band.first.."–"..band.last,x+16,216,352,"heading",i==1 and "red" or i==3 and "green" or "gold","center")
      UI.text(eventText(def.outcomes[i]),x+16,285,352,"body","white","center")
    end
    if anim then dieDraw(p.die,math.floor(A.anim.t*127)%p.die+1,602,450,true)
    else dieDraw(p.die,"?",602,450,false) end
    button(T("Roll d","Rzuć d")..p.die,420,555,440,60,function()
      if R.rollEvent(r,A.data.profile) then save();animate("event",.78) end
    end,"space",{primary=true,disabled=anim~=nil})
  else
    dieDraw(p.die,e.roll,602,145,false)
    local message=eventText(e.outcome)
    if e.trinket then message=T("You received: ","Otrzymano: ")..name(C.find(C.trinkets,e.trinket))
    elseif e.outcome.kind=="remove" then message=T("Choose a trinket to release, or keep them all.","Wybierz trinkiet do usunięcia lub zachowaj wszystkie.") end
    UI.text(message,100,235,1080,"heading","gold","center")
    if e.outcome.kind=="remove" then
      for i,id in ipairs(p.trinkets) do
        local t=C.find(C.trinkets,id)
        local x=180+((i-1)%2)*465;local y=304+math.floor((i-1)/2)*68
        button(name(t).."  |  "..trinketRule(t),x,y,450,54,function() if R.finishEvent(r,i) then refresh() end end,tostring(i),{font="small"})
      end
      button(T("Keep all","Zachowaj wszystkie"),420,555,440,60,function() if R.finishEvent(r,0) then refresh() end end,"space",{primary=true})
    else
      button(T("Continue","Kontynuuj"),420,460,440,60,function() if R.finishEvent(r) then refresh() end end,"space",{primary=true})
    end
  end
  runBack()
end
function S.reward(r)
  local q,p=r.reward,r.player
  local sub="+"..q.gold.." G  /  +"..q.xp.." XP"
  if q.bonusGold then sub=sub.."  /  +"..q.bonusGold..T(" G (full trinket slots)"," G (pełne sloty trinkietów)") end
  if q.kind=="boss" then sub=sub.."  /  "..T("Full heal","Pełne leczenie") end
  if q.stage=="level" then
    local o={}
    for i,id in ipairs(q.levelOptions) do
      local v=C.find(R.levelUpgrades,id)
      o[i]={title=name(v),desc=T(v.desc,v.descPL),fn=function() if R.pickLevel(r,i) then refresh() end end}
    end
    optionCards(T("Level up","Awans poziomu"),sub.."  |  "..T("Choose a stat upgrade","Wybierz ulepszenie statystyk").." ("..q.levels..")",r,o)
  elseif q.stage=="drop" then
    local trinket=q.drop=="trinket"
    local title=trinket and T("Mini-boss defeated","Miniboss pokonany") or q.kind=="boss" and T("Chapter cleared","Rozdział ukończony") or T("Card found","Znaleziona karta")
    runHeader(r,title,sub)
    UI.text(trinket and T("Choose one bound trinket. It cannot be replaced.","Wybierz jeden związany trinkiet. Nie można go wymienić.") or T("Choose a card or skip the reward.","Wybierz kartę lub pomiń nagrodę."),48,149,1184,"body","muted","center")
    for i,id in ipairs(q.choices) do
      local v=C.find(trinket and C.trinkets or C.cards,id)
      local x=640-#q.choices*200+8+(i-1)*400;local y=194
      local tone=trinket and (v.cursed and "red" or "gold") or tierColor(v)
      local hover=UI.hit(x,y,384,345,function()
        if not trinket and #p.cards>=Cards.slots then A.replaceReward=i;UI.focus=0;UI.buttons={}
        elseif R.pickReward(r,i) then refresh() end
      end,tostring(i),false)
      UI.panel(x,y,384,345,hover and "raised" or trinket and "trinket" or "cardpanel")
      UI.rect(x,y,384,345,tone,"line")
      UI.text(trinket and (v.cursed and T("CURSED TRINKET","PRZEKLĘTY TRINKIET") or T("TRINKET","TRINKIET")) or rarity(v),x+12,y+15,360,"small",tone,"center")
      UI.art("assets/"..(trinket and "trinkets" or "cards").."/"..id..".png",x+100,y+50,184,139,tone)
      UI.text(name(v),x+14,y+197,356,"heading",tone,"center")
      UI.text(trinket and trinketRule(v) or cardRule(v,p),x+16,y+245,352,"body","white","center")
      UI.text(T("Choose","Wybierz").." ["..i.."]",x+16,y+307,352,"small","gold","center")
    end
    button(T("Skip reward","Pomiń nagrodę"),420,563,440,48,function() if R.pickReward(r,0) then refresh() end end,"space")
    runBack()
    if A.replaceReward then
      local i=A.replaceReward
      replaceModal(r,q.choices[i],function(j)
        if R.pickReward(r,i,j) then A.replaceReward=nil;refresh() end
      end,function() A.replaceReward=nil;UI.focus=0;UI.buttons={} end)
    end
  else
    local title=q.kind=="boss" and T("Chapter cleared","Rozdział ukończony") or q.kind=="final" and T("Final boss defeated","Finałowy boss pokonany") or T("Victory","Zwycięstwo")
    runHeader(r,title,sub)
    UI.text(q.selected and q.selected~="skipped" and T("Reward collected.","Nagroda odebrana.") or T("Battle rewards collected.","Nagrody za walkę odebrane."),100,255,1080,"heading","gold","center")
    if q.kind=="boss" then UI.text(T("Your health is fully restored.","Twoje zdrowie zostało w pełni odnowione."),100,315,1080,"body","green","center") end
    button(T("Continue","Kontynuuj"),420,445,440,60,function() if R.reward(r) then refresh() end end,"space",{primary=true})
    runBack()
  end
end
function S.treasure(r)
  runHeader(r,T("Hidden treasure","Ukryty skarb"),T("You discovered an abandoned chest.","Odnaleziono porzuconą skrzynię."))
  UI.art("assets/ui/treasure.png",520,175,240,200,"gold")
  UI.text("+"..r.treasure.gold.." G",100,405,1080,"title","gold","center")
  button(T("Continue","Kontynuuj"),420,513,440,60,function() if R.finishTreasure(r) then refresh() end end,"space",{primary=true})
  runBack()
end
function S.final_gate(r)
  UI.background("final")
  runHeader(r,T("The final gate","Brama finału"),T("All three chapter bosses have fallen.","Wszyscy trzej bossowie rozdziałów zostali pokonani."))
  UI.art("assets/enemies/fatebreaker.png",520,165,240,230,"red")
  UI.text(name(C.final),140,408,1000,"heading","gold","center")
  button(T("Face the final boss","Zmierz się z finałowym bossem"),390,485,500,66,function() if R.enterFinal(r) then refresh() end end,"return",{primary=true})
  runBack()
end
function S.result(r)
  local won=r.outcome=="won"
  heading(won and T("Campaign complete","Kampania ukończona") or T("Run ended","Koniec rozgrywki"),T("Permanent unlocks have been saved.","Trwałe odblokowania zostały zapisane."))
  UI.text(won and T("The Fatebreaker has fallen.","Łamacz losu został pokonany.") or T("Your journey ends here.","Twoja wyprawa kończy się tutaj."),110,240,1060,"title",won and "gold" or "red","center")
  UI.text(T("Battles won: ","Wygrane walki: ")..r.wins.."   |   "..T("Chapter: ","Rozdział: ")..r.chapter.."   |   "..T("Level: ","Poziom: ")..r.player.level,110,330,1060,"medium","white","center")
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
      UI.text(trinketRule(t),720,y+28,430,"tiny","white")
    else UI.text(T("Empty trinket slot","Pusty slot trinkietu"),674,y+18,480,"small","muted") end
  end
  UI.text(T("Trinkets cannot be replaced. Only purification can remove them.","Trinkietów nie można wymieniać. Usunięcie tylko przez oczyszczenie."),112,535,1056,"tiny","muted")
  button(T("Close","Zamknij"),480,565,320,48,function() A.inventory=nil;UI.focus=0;UI.buttons={} end,"escape")
end
function S.draw(app)
  A=app
  if A.screen=="run" and A.data.run then
    local r=A.data.run; local fn=S[r.screen]; if fn then fn(r) end
  else local fn=S[A.screen]; if fn then fn() end end
  if A.inventory and A.screen=="run" and A.data.run then inventory(A.data.run) end
  if A.saveError then UI.text(T("Save failed — check disk space and permissions.","Błąd zapisu — sprawdź miejsce i uprawnienia."),40,696,1200,"tiny","red","center") end
end
return S
