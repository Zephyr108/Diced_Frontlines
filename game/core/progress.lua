local C=require("game.data.content")
local U=require("game.core.util")
local P={}
P.difficulties={
 {id="standard",en="Standard",pl="Standard",scale=1},
 {id="veteran",en="Veteran",pl="Weteran",scale=1.10},
 {id="nightmare",en="Nightmare",pl="Koszmar",scale=1.22}}
P.requirements={
 battles10={"Win 10 battles","Wygraj 10 walk"},events10={"Complete 10 events","Ukończ 10 wydarzeń"},
 chapter2={"Defeat chapter II boss","Pokonaj bossa II rozdziału"},campaign={"Win the campaign","Ukończ kampanię"},
 veteran={"Win a Veteran campaign","Ukończ kampanię Weteran"},packs3={"Open 3 packs","Otwórz 3 paczki"},
 elite={"Defeat a mini-boss","Pokonaj minibossa"},chapter={"Defeat a chapter boss","Pokonaj bossa rozdziału"}}
function P.normalize(p)
  for _,k in ipairs({"runs","wins","battles","bestChapter","bestEndless"}) do p[k]=p[k] or 0 end
  p.flags=p.flags or {};p.history=p.history or {};p.bestiary=p.bestiary or {}
  p.veteranWins=p.veteranWins or 0;p.nightmareWins=p.nightmareWins or 0
  p.specials=p.specials or 0;p.events=p.events or 0;p.packs=p.packs or 0
  p.difficulty=math.max(p.difficulty or 1,p.wins>0 and 2 or 1,p.veteranWins>0 and 3 or 1)
  if p.battles>=10 then p.flags.battles10=true end
  if p.events>=10 then p.flags.events10=true end
  if p.bestChapter>=1 then p.flags.chapter=true end
  if p.bestChapter>=2 then p.flags.chapter2=true end
  if p.wins>0 then p.flags.campaign=true end
  if p.veteranWins>0 then p.flags.veteran=true end
  if p.packs>=3 then p.flags.packs3=true end
  return p
end
function P.discover(p,b)
  for _,e in ipairs(b.enemies) do
    local entry=p.bestiary[e.id] or {seen=0,kills=0}
    p.bestiary[e.id]=entry
    if not e.discovered then entry.seen=entry.seen+1;e.discovered=true end
    if e.hp<=0 and not e.counted then entry.kills=entry.kills+1;e.counted=true end
  end
end
function P.finish(p,r,outcome)
  if r.recorded then return false end
  r.recorded=true;r.outcome=outcome
  if outcome=="won" and r.mode=="campaign" then
    p.wins=p.wins+1
    if r.difficulty==2 then p.veteranWins=p.veteranWins+1 end
    if r.difficulty==3 then p.nightmareWins=p.nightmareWins+1 end
    p.difficulty=math.min(3,math.max(p.difficulty,r.difficulty+1))
  end
  local rec={class=r.player.class,mode=r.mode,difficulty=r.difficulty,seed=r.seed,outcome=outcome,chapter=r.chapter,wins=r.wins,level=r.player.level,gold=r.gold,
    cards=U.copy(r.player.cards),trinkets=U.copy(r.player.trinkets),rooms=r.rooms or 0,turns=r.turns or 0,specials=r.specials or 0,damage=r.damage or 0,
    enemy=r.battle and r.battle.enemies[1].id or r.lastEnemy}
  table.insert(p.history,1,rec);while #p.history>50 do table.remove(p.history) end
  P.normalize(p)
  return true
end
return P
