local UI=require("game.ui.ui")
local C=require("game.data.content")
local R=require("game.core.run")
local B=require("game.core.battle")
local Map=require("game.core.map")
local Cards=require("game.core.cards")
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
local function runBack() back(T("Save & menu","Zapisz i wróć"),goMenu) end
function S.menu()
  UI.background("menu")
  UI.text("DICED",64,146,590,"hero","gold")
  UI.text("FRONTLINES",64,217,640,"hero","white")
  UI.text(T("A tactical journey through a world ruled by chance.","Taktyczna wyprawa przez świat rządzony przez los."),68,309,570,"medium","muted")
  UI.line(68,380,606,380,"gold",2)
  UI.text("2.0  /  "..T("Prototype 0.2","Prototyp 0.2"),68,394,550,"small","muted")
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
  heading(T("Collection","Kolekcja"),T("Earn permanent unlocks by exploring the frontlines.","Zdobywaj trwałe odblokowania podczas wypraw."))
  local p=A.data.profile
  UI.panel(48,145,1184,82)
  UI.text(T("Runs: ","Rozgrywki: ")..p.runs.."     "..T("Battles won: ","Wygrane walki: ")..p.battles.."     "..T("Victories: ","Zwycięstwa: ")..p.wins.."     "..T("Endless record: ","Rekord Endless: ")..p.bestEndless,68,174,1144,"medium","white","center")
  local sections={{T("Classes","Klasy"),C.classes},{T("Guard dice","Kości obrony"),C.defenseDice},{T("Cards","Karty"),C.cards}}
  for j,section in ipairs(sections) do
    local x=48+(j-1)*400
    UI.panel(x,250,384,365)
    UI.text(section[1],x+20,266,344,"heading","gold")
    for i,v in ipairs(section[2]) do
      local open=R.unlocked(v,p)
      UI.text(name(v),x+20,317+(i-1)*30,235,"small",open and "white" or "muted")
      local tier=v.tier and ({common=T("Common","Zwykła"),rare=T("Rare","Rzadka"),epic=T("Epic","Epicka")})[v.tier]
      UI.text(tier or (open and T("Ready","Dostępne") or T("Locked","Zablok.")),x+250,317+(i-1)*30,116,"tiny",v.tier=="epic" and "gold" or (open and "green" or "red"),"right")
    end
  end
  back()
end
local labels={battle={"Battle","Walka"},multi={"Ambush","Zasadzka"},shop={"Shop","Sklep"},elite={"Mini-boss","Miniboss"},event={"Event","Wydarzenie"},rest={"Camp","Obóz"},boss={"Boss","Boss"}}
local colors={battle="blue",multi="red",shop="gold",elite="red",event="blue",rest="green",boss="gold"}
local function nodeLabel(kind) return T(labels[kind][1],labels[kind][2]) end
local function xy(row,lane) return 60+(row-1)*246,205+(lane-1)*140 end
function S.map(r)
  local chapter=C.chapters[(r.chapter-1)%#C.chapters+1]
  UI.background(chapter.id)
  runHeader(r,T("Chapter ","Rozdział ")..r.chapter,T(chapter.en,chapter.pl).."  /  "..(r.mode=="campaign" and T("Campaign","Kampania") or "Endless"))
  UI.text(T("Choose a connected location.","Wybierz połączoną lokację."),50,142,1180,"body","muted")
  for row=1,4 do for lane=1,3 do
    if r.map.rows[row][lane] then
      local x,y=xy(row,lane)
      for l=1,3 do if math.abs(lane-l)<=1 and r.map.rows[row+1][l] then
        local x2,y2=xy(row+1,l)
        local done=r.map.path[row]==lane and r.map.path[row+1]==l
        UI.line(x+82,y+43,x2+82,y2+43,done and "gold" or "border",done and 3 or 1)
      end end
    end
  end end
  for row=1,5 do
    for lane=1,3 do
      local n=r.map.rows[row][lane]
      if n then
        local x,y=xy(row,lane)
        local available=Map.available(r.map,row,lane)
        local visited=r.map.path[row]==lane
        local hover=UI.hit(x,y,164,88,function() if R.chooseNode(r,row,lane,A.data.profile) then refresh() end end,available and tostring(lane) or nil,not available)
        UI.panel(x,y,164,88,(available or visited) and "raised" or "panel")
        if available or visited then UI.rect(x,y,164,88,hover and "white" or (visited and "gold" or colors[n.kind]),"line") end
        UI.text(nodeLabel(n.kind),x+4,y+12,156,"medium",(available or visited) and "white" or "muted","center")
        UI.text(visited and T("Visited","Odwiedzone") or (available and T("Enter  [","Wejdź  [")..lane.."]" or "—"),x+4,y+53,156,"small",visited and "gold" or "muted","center")
      end
    end
  end
  UI.text(T("Only highlighted nodes are reachable.","Dostępne są wyłącznie podświetlone lokacje."),48,656,870,"small","muted")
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
  return ({common=T("Common","Zwykła"),rare=T("Rare","Rzadka"),epic=T("Epic","Epicka")})[card.tier]
end
local function tierColor(card) return ({common="muted",rare="blue",epic="gold"})[card.tier] end
local function effectText(effect,amount)
  local labels={damage=T("damage","obrażeń"),pierce=T("piercing damage","obrażeń przebijających"),guard=T("guard","osłony"),heal=T("healing","leczenia")}
  return "+"..amount.." "..labels[effect]
end
local function cardRule(card,p)
  local rule=Cards.rule(card,p.die)
  return T("Roll ","Wynik ")..Cards.faces(rule).."  →  "..effectText(card.effect,rule.amount)
end

local function logText(log)
  local a=log.args
  if log.key=="turn" then return T("Turn ","Tura ")..a[1]
  elseif log.key=="hit" then return T("Hit ","Trafienie: ")..enemyName(a[1]).."  −"..a[2].." HP"
  elseif log.key=="enemyHit" then return enemyName(a[1])..T(" attacks: "," atakuje: ")..a[2]..T(" damage, "," obrażeń, ")..a[3]..T(" blocked"," zablokowano")
  elseif log.key=="special" then return T("SPECIAL: ","SPECJALNY: ")..T(C.find(C.classes,a[1]).skill,C.find(C.classes,a[1]).skillPL)
  elseif log.key=="card" then return name(C.find(C.cards,a[1])).." → "..effectText(a[3],a[2])
  end
  return log.key
end
function S.battle(r)
  local b,p=r.battle,r.player
  UI.background(b.kind=="final" and "final" or C.chapters[(r.chapter-1)%3+1].id)
  runHeader(r,b.kind=="final" and T("Final battle","Finałowa walka") or nodeLabel(b.kind),T("Turn ","Tura ")..b.turn.."   /   "..T("Choose a target, then roll your class die.","Wybierz cel, następnie rzuć kością klasową."))
  UI.panel(48,142,356,200)
  UI.art("assets/characters/"..p.class..".png",65,151,134,168,"gold")
  UI.text(name(class(p)),205,164,190,"medium")
  UI.text(T("Attack +","Atak +")..p.atk.."\n"..T("Guard +","Osłona +")..p.def.."\n"..T("Skill +","Moc +")..p.power,205,202,190,"small","muted")
  UI.bar(205,294,178,11,p.hp,p.maxhp,"green")
  for i,e in ipairs(b.enemies) do
    local ww=#b.enemies==1 and 804 or 394; local x=428+(i-1)*410
    local hover=UI.hit(x,142,ww,200,function() if B.selectTarget(b,i) then save() end end,"f"..i,e.hp<=0 or b.phase~="ready")
    UI.panel(x,142,ww,200,b.target==i and "raised" or "panel")
    if b.target==i or hover then UI.rect(x,142,ww,200,"gold","line") end
    UI.art("assets/enemies/"..e.id..".png",x+12,150,132,174,"red")
    UI.text(name(e),x+146,158,ww-158,"medium",e.hp>0 and "white" or "muted")
    UI.text(T("Incoming: ","Atak: ")..e.intent.."  |  "..T("Armor: ","Pancerz: ")..(e.armor+e.armorBonus),x+146,194,ww-158,"small",e.hp>0 and "red" or "muted")
    UI.bar(x+146,233,ww-166,14,e.hp,e.maxhp,"red")
    UI.text(e.hp.."/"..e.maxhp.." HP",x+146,254,ww-158,"tiny","muted")
    local traits={drain=T("Heals 2 on damage","Leczy 2 przy trafieniu"),burn=T("Extra damage every 3 turns","Dodatkowe obrażenia co 3 tury"),fortify=T("Extra armor every 2 turns","Dodatkowy pancerz co 2 tury"),fate=T("Extra damage every 2 turns","Dodatkowe obrażenia co 2 tury")}
    UI.text(e.hp<=0 and T("Defeated","Pokonany") or (traits[e.trait] or T("Select target [F","Wybierz cel [F")..i.."]"),x+146,280,ww-158,"tiny","muted")
  end
  local prev=b.phase=="rolled" and b.roll or b.last
  local info=b.phase=="rolled" and B.plan(p,b.roll) or b.last
  UI.panel(48,357,356,146)
  UI.text(T("CLASS DIE","KOŚĆ KLASOWA").."  d"..p.die,60,366,176,"small","gold")
  UI.text(T("GUARD","OBRONA")..(p.defDie>0 and "  d"..p.defDie or ""),240,366,152,"small","muted")
  local v=prev and prev.attack or "—"
  local dv=p.defDie>0 and (prev and prev.defense or "—") or "—"
  if UI.image("assets/dice/d"..p.die..".png") then UI.art("assets/dice/d"..p.die..".png",103,397,68,68,"gold") end
  if p.defDie>0 and UI.image("assets/dice/d"..p.defDie..".png") then UI.art("assets/dice/d"..p.defDie..".png",285,397,68,68,"blue") end
  UI.text(v,60,398,176,"title",info and info.special and "gold" or "white","center")
  UI.text(dv,240,398,152,"title","blue","center")
  UI.text(info and info.special and T("SPECIAL!","SPECJALNY!") or (prev and (b.phase=="rolled" and T("Current roll","Bieżący wynik") or T("Last roll","Ostatni wynik")) or T("Ready","Gotowa")),60,475,176,"tiny",info and info.special and "gold" or "muted","center")
  UI.text(p.defDie>0 and T("Extra block","Dodatkowy blok") or T("Not equipped","Brak kości"),240,475,152,"tiny","muted","center")
  UI.text(T("ACTIVE CARDS","AKTYWNE KARTY"),428,353,804,"small","muted")
  local fired={}
  for _,c in ipairs(info and info.triggered or {}) do fired[c.id]=true end
  for i=1,Cards.slots do
    local x=428+(i-1)*270
    local card=C.find(C.cards,p.cards[i])
    UI.panel(x,382,264,121,card and "raised" or "panel")
    if card then
      UI.text(name(card),x+10,391,244,"small",tierColor(card))
      UI.text(cardRule(card,p),x+10,421,244,"tiny","white")
      UI.text(fired[card.id] and (b.phase=="rolled" and T("WILL TRIGGER","ZADZIAŁA") or T("LAST TURN: TRIGGERED","OSTATNIA TURA: AKTYWNA")) or rarity(card),x+10,472,244,"tiny",fired[card.id] and "green" or tierColor(card))
      if fired[card.id] then UI.rect(x,382,264,121,"green","line") end
    else
      UI.text(T("Empty slot","Puste miejsce"),x+10,415,244,"body","muted","center")
      UI.text(T("Find cards in shops","Szukaj kart w sklepach"),x+10,452,244,"tiny","muted","center")
    end
  end
  UI.panel(48,515,922,109)
  if b.phase=="rolled" then
    UI.text(T("Preview: ","Podgląd: ")..(info.damage+info.pierce)..T(" raw damage | "," obr. przed pancerzem | ")..info.guard..T(" guard | "," osłony | ")..info.heal..T(" healing"," leczenia"),62,525,895,"small","gold")
    UI.text(T("Keep the result or use your Fate Relic to reroll attack.","Zachowaj wynik albo użyj reliktu do przerzutu ataku."),62,550,895,"small","muted")
  else
    if b.last then UI.text(T("Last turn: ","Ostatnia tura: ")..b.last.damage..T(" damage | "," obrażeń | ")..b.last.guard..T(" guard | "," osłony | ")..b.last.heal..T(" healed"," leczenia"),62,525,895,"small","white") end
    if #b.log>=2 then UI.text(logText(b.log[#b.log-1]),62,550,895,"small","muted") end
    UI.text(T("Special (max): ","Specjalny (maks.): ")..T(class(p).skill,class(p).skillPL),62,574,895,"small","gold")
  end
  UI.text(T(class(p).desc,class(p).descPL),62,599,895,"tiny","gold")
  local pending=b.phase=="rolled"
  button(pending and T("Keep & attack [Space]","Zachowaj i atakuj") or T("Roll & attack [Space]","Rzuć i atakuj"),990,515,242,109,function()
    local ok
    if pending then ok=R.commit(r,A.data.profile) else ok=R.roll(r,A.data.profile) end
    if ok then refresh() end
  end,"space",{primary=true,font="small"})
  button(T("Reroll [R]","Przerzut [R]").." ("..b.rerolls..")",48,645,195,48,function() if R.reroll(r,A.data.profile) then refresh() end end,"r",{disabled=not pending or b.rerolls<1 or p.die==1,font="small"})
  UI.text(T("Select enemy with mouse or F1 / F2.","Wybierz przeciwnika myszą albo F1 / F2."),263,656,720,"tiny","muted")
  runBack()
end
function S.shop(r)
  UI.background("shop")
  local p=r.player
  runHeader(r,T("The merchant","Kupiec"),T("Cards: ","Karty: ")..#p.cards.."/"..Cards.slots.."   |   "..T("Guard die: ","Kość obrony: ")..(p.defDie>0 and "d"..p.defDie or T("none","brak")))
  for i,offer in ipairs(r.shop.offers) do
    local it=R.offerEntry(offer); local sold=r.shop.sold[i]
    local y=145+(i-1)*90
    UI.panel(48,y,1184,80)
    local path=offer.kind=="card" and "assets/cards/"..it.id..".png" or (offer.kind=="defense" and "assets/dice/d"..it.sides..".png" or "assets/items/"..it.id..".png")
    UI.art(path,59,y+4,72,72,offer.kind=="card" and tierColor(it) or "gold")
    UI.text(name(it),155,y+9,550,"medium",offer.kind=="card" and tierColor(it) or "white")
    local desc
    if offer.kind=="card" then desc=rarity(it).."  |  "..cardRule(it,p)
    elseif offer.kind=="defense" then desc=T("Roll automatically once per turn; replaces lower guard die.","Automatyczny rzut raz na turę; zastępuje słabszą kość obrony.")
    else desc=T(it.desc,it.descPL) end
    UI.text(desc,155,y+43,790,"small","muted")
    button(sold and T("Sold","Sprzedane") or T("Buy ","Kup ")..it.cost.." G",970,y+16,240,48,function()
      if offer.kind=="card" and #p.cards>=Cards.slots then A.replaceOffer=i; UI.focus=0; UI.buttons={}
      elseif R.buy(r,i) then save() end
    end,tostring(i),{disabled=not R.canBuy(r,i)})
  end
  button(T("Leave shop","Opuść sklep"),48,645,300,48,function() if R.leaveShop(r) then A.replaceOffer=nil; refresh() end end,"space",{primary=true})
  runBack()
  if A.replaceOffer then
    local idx=A.replaceOffer
    local offer=r.shop.offers[idx]
    if not offer or not R.canBuy(r,idx) then A.replaceOffer=nil; return end
    -- Modal: block underlying controls.
    UI.buttons={}
    UI.color("dark",.88); love.graphics.rectangle("fill",0,0,UI.W,UI.H)
    UI.panel(180,166,920,388,"raised")
    UI.text(T("Replace a card","Zastąp kartę"),205,187,870,"heading","gold","center")
    UI.text(T("Buying ","Kupujesz ")..name(R.offerEntry(offer))..T(". Choose one card to discard permanently.",". Wybierz kartę do trwałego odrzucenia."),205,236,870,"small","muted","center")
    for j,id in ipairs(p.cards) do
      local card=C.find(C.cards,id)
      button(name(card).."   |   "..cardRule(card,p),210,282+(j-1)*62,860,52,function()
        if R.buy(r,idx,j) then A.replaceOffer=nil; refresh() end
      end,tostring(j),{font="small"})
    end
    button(T("Cancel","Anuluj"),510,487,260,48,function() A.replaceOffer=nil; UI.focus=0; UI.buttons={} end,"escape")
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
function S.event(r)
  optionCards(T("The forsaken altar","Opuszczony ołtarz"),T("An ancient altar offers a bargain.","Starożytny ołtarz oferuje układ."),r,{
    {title=T("Treasure","Skarb"),desc=T("Take 16 gold.","Zabierz 16 złota."),fn=function() if R.event(r,1) then refresh() end end},
    {title=T("Blood pact","Krwawy pakt"),desc=T("Lose 6 HP. Gain 2 skill power.","Strać 6 PŻ. Zyskaj 2 mocy umiejętności."),disabled=r.player.hp<=6 or r.player.power>=R.maxPower,fn=function() if R.event(r,2) then refresh() end end},
    {title=T("Blessing","Błogosławieństwo"),desc=T("Restore 9 HP.","Odnów 9 PŻ."),fn=function() if R.event(r,3) then refresh() end end}
  })
end
function S.reward(r)
  local o={}
  local n={{T("Recover","Leczenie"),T("Heal 20% of max HP.","Odnów 20% maks. PŻ.")},{T("Strength","Siła"),T("+1 attack.","+1 ataku.")},{T("Aegis","Egida"),T("+1 guard.","+1 osłony.")},{T("Focus","Skupienie"),T("+1 skill power.","+1 mocy umiejętności.")}}
  for i,v in ipairs(n) do local choice=i; o[i]={title=v[1],desc=v[2],disabled=(choice==3 and r.player.def>=R.maxGuard) or (choice==4 and r.player.power>=R.maxPower),fn=function() if R.reward(r,choice) then refresh() end end} end
  local last=r.battle and r.battle.last
  local ending=last and ("  |  "..T("Final roll ","Ostatni rzut ")..last.attack..(last.special and T(" SPECIAL"," SPECJALNY") or "")) or ""
  optionCards(T("Victory","Zwycięstwo"),"+"..r.reward.gold.." G  /  +"..r.reward.xp.." XP"..ending,r,o)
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
function S.draw(app)
  A=app
  if A.screen=="run" and A.data.run then
    local r=A.data.run; local fn=S[r.screen]; if fn then fn(r) end
  else local fn=S[A.screen]; if fn then fn() end end
  if A.saveError then UI.text(T("Save failed — check disk space and permissions.","Błąd zapisu — sprawdź miejsce i uprawnienia."),40,696,1200,"tiny","red","center") end
end
return S
