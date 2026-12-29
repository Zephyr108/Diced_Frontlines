local Codec=require("game.core.codec")
local R=require("game.core.run")
local C=require("game.data.content")
local Cards=require("game.core.cards")
local Trinkets=require("game.core.trinkets")
local Progress=require("game.core.progress")
local A=require("game.data.actions")
local Status=require("game.core.status")
local EC=require("game.data.enemy_combat")
local S={}
local function validProfile(data)
  if type(data)~="table" or type(data.profile)~="table" or type(data.profile.flags)~="table" or data.profile.version~=1 or type(data.settings)~="table" then return false end
  for _,k in ipairs({"runs","wins","battles","bestChapter","bestEndless"}) do if type(data.profile[k])~="number" then return false end end
  if data.settings.lang~="pl" and data.settings.lang~="en" then return false end
  return type(data.settings.fullscreen)=="boolean"
end
local function valid(data)
  if not validProfile(data) or data.version~=9 then return false end
  for _,k in ipairs({"specials","packs","events","veteranWins","nightmareWins","difficulty"}) do if type(data.profile[k])~="number" then return false end end
  local profile=data.profile
  if type(profile.history)~="table" or #profile.history>50 or type(profile.bestiary)~="table" or profile.difficulty<1 or profile.difficulty>3 or profile.difficulty%1~=0 then return false end
  for _,h in ipairs(profile.history) do if type(h)~="table" or not C.find(C.classes,h.class) or type(h.seed)~="number" or not Progress.difficulties[h.difficulty] or (h.mode~="campaign" and h.mode~="endless") or type(h.cards)~="table" or type(h.trinkets)~="table" or type(h.chapter)~="number" or type(h.wins)~="number" or type(h.level)~="number" or not ({won=true,lost=true,abandoned=true})[h.outcome] then return false end end
  for _,v in pairs(profile.bestiary) do if type(v)~="table" or type(v.seen)~="number" or type(v.kills)~="number" then return false end end
  if not C.find(C.skins,data.settings.skin) or not ({[1]=true,[1.5]=true,[2]=true})[data.settings.speed] or type(data.settings.sound)~="boolean" then return false end
  local r=data.run
  if r then
    if type(r)~="table" or r.version~=9 or type(r.player)~="table" or type(r.map)~="table" or type(r.map.rows)~="table" or type(r.map.path)~="table" or type(r.map.row)~="number" or type(r.map.lane)~="number" then return false end
    local depth=#r.map.rows
    if (depth~=11 and depth~=12) or r.map.row<0 or r.map.row>depth or r.map.row%1~=0 or r.map.lane<1 or r.map.lane>5 or r.map.lane%1~=0 or type(r.map.route)~="table" then return false end
    for row=1,depth do
      if type(r.map.rows[row])~="table" then return false end
      for lane,node in pairs(r.map.rows[row]) do
        if type(lane)~="number" or lane<1 or lane>5 or lane%1~=0 or type(node)~="table" or not ({battle=true,multi=true,shop=true,event=true,rest=true,treasure=true,elite=true,boss=true})[node.kind] or type(node.next)~="table" then return false end
        for _,e in ipairs(node.next) do
          if type(e)~="table" or type(e.row)~="number" or e.row<=row or e.row>depth or not r.map.rows[e.row] or not r.map.rows[e.row][e.lane] then return false end
        end
      end
    end
    if r.map.row>0 and (not r.map.rows[r.map.row][r.map.lane] or r.map.path[r.map.row]~=r.map.lane) then return false end
    if type(r.seed)~="number" or r.seed<1 or r.seed>=2147483647 or type(r.rng)~="number" or r.rng<1 or r.rng>=2147483647 or not Progress.difficulties[r.difficulty] then return false end
    if r.mode~="campaign" and r.mode~="endless" then return false end
    for _,k in ipairs({"gold","chapter","wins","rooms","turns","specials","damage"}) do if type(r[k])~="number" then return false end end
    local p=r.player
    for _,k in ipairs({"hp","maxhp","atk","def","power","reroll","level","xp","die","defDie","goldBonus"}) do if type(p[k])~="number" then return false end end
    local class=C.find(C.classes,p.class)
    if not class or p.die~=class.die or not ({[0]=true,[4]=true,[6]=true,[8]=true})[p.defDie] then return false end
    if type(p.unlocks)~="table" or type(p.revived)~="boolean" or type(p.items)~="table" or type(p.cards)~="table" or #p.cards>Cards.slots then return false end
    if type(p.skills)~="table" or #p.skills>2 then return false end
    local learned={};for _,id in ipairs(p.skills) do if learned[id] or not A.learnEntry(p,id) then return false end;learned[id]=true end
    local seen={}
    for _,id in ipairs(p.cards) do if not C.find(C.cards,id) or seen[id] then return false end; seen[id]=true end
    if type(p.trinkets)~="table" or #p.trinkets>Trinkets.slots then return false end
    seen={}
    for _,id in ipairs(p.trinkets) do if not C.find(C.trinkets,id) or seen[id] then return false end;seen[id]=true end
    local screens={map=true,battle=true,shop=true,pack=true,event=true,rest=true,treasure=true,reward=true,final_gate=true,result=true}
    if not screens[r.screen] then return false end
    if r.screen=="battle" then
      local b=r.battle
      if type(b)~="table" or type(b.enemies)~="table" or #b.enemies<1 or #b.enemies>3 or type(b.energy)~="number" or b.energy<0 or b.energy>A.energyLimit(p.class) or type(b.rerollUses)~="number" or type(b.rerolls)~="number" or b.rerolls<0 or b.rerollUses<0 or b.rerollUses+b.rerolls>2 or type(b.rerollGrant)~="boolean" or type(b.momentum)~="number" or b.momentum<0 or b.momentum>2 or type(b.cooldowns)~="table" or type(b.state)~="table" or type(b.log)~="table" or (b.phase~="ready" and b.phase~="rolled") then return false end
      if b.selected and not A.find(p,b.selected) then return false end
      for id,n in pairs(b.cooldowns) do if not A.find(p,id) or type(n)~="number" or n<0 or n>A.find(p,id).cd then return false end end
      for _,k in ipairs({"combo","rage","focus","souls","servant"}) do if type(b.state[k])~="number" or b.state[k]<0 or b.state[k]>4 then return false end end
      for _,e in ipairs(b.enemies) do
        if type(e)~="table" or type(e.status)~="table" or not ({attack=true,heavy=true,charge=true,guard=true,heal=true,special=true,wait=true,buff=true})[e.intentKind] or type(e.intent)~="number" or type(e.intentAmount)~="number" then return false end
        if not EC.types[e.id] or e.die~=EC.types[e.id].die or type(e.force)~="number" or e.force<1 or type(e.stagger)~="number" or e.stagger<0 or e.stagger>=100 or type(e.cards)~="table" then return false end
        for _,id in ipairs(e.cards) do if not EC.cards[id] then return false end end
        for id,st in pairs(e.status) do
          local max=Status.duration[id]
          if not max or type(st)~="table" or type(st.amount)~="number" or st.amount<1 or type(st.turns)~="number" or st.turns<1 or st.turns>max then return false end
        end
      end
      if b.phase=="rolled" then
        local roll=b.roll
        if type(roll)~="table" or type(roll.attack)~="number" or roll.attack<1 or roll.attack>p.die or roll.attack%1~=0 or type(roll.defense)~="number" or roll.defense<0 or roll.defense>p.defDie or (p.defDie>0 and roll.defense<1) or not b.enemies[roll.target] or not A.find(p,roll.action) then return false end
      end
    end
    if r.screen=="shop" or r.screen=="pack" then
      if type(r.shop)~="table" or type(r.shop.offers)~="table" or type(r.shop.sold)~="table" then return false end
      for _,offer in ipairs(r.shop.offers) do
        if type(offer)~="table" or not ({item=true,card=true,defense=true,pack=true,trinket=true})[offer.kind] or not R.offerEntry(offer) then return false end
      end
    end
    if r.screen=="pack" then
      if type(r.pack)~="table" or type(r.pack.choices)~="table" or #r.pack.choices~=3 then return false end
      local seenCards={}
      for _,id in ipairs(r.pack.choices) do if not C.find(C.cards,id) or seenCards[id] or Cards.owns(p,id) then return false end;seenCards[id]=true end
    end
    if r.screen=="event" then
      local e=r.event
      if type(e)~="table" or not C.find(C.events,e.id) then return false end
      if e.roll and (type(e.roll)~="number" or e.roll<1 or e.roll>p.die or e.roll%1~=0 or type(e.outcome)~="table" or not ({hurt=true,heal=true,gold=true,losegold=true,atk=true,power=true,trinket=true,remove=true,reveal=true,card=true,swapcard=true})[e.outcome.kind] or type(e.outcome.amount)~="number") then return false end
    end
    if r.screen=="treasure" and (type(r.treasure)~="table" or type(r.treasure.gold)~="number") then return false end
    if r.screen=="reward" then
      local q=r.reward
      if type(q)~="table" or not ({battle=true,multi=true,elite=true,boss=true,final=true})[q.kind] or type(q.gold)~="number" or type(q.xp)~="number" or type(q.levels)~="number" or q.levels<0 or q.levels%1~=0 or type(q.choices)~="table" then return false end
      if q.stage=="drop" then
        local list=q.drop=="card" and C.cards or q.drop=="trinket" and C.trinkets
        if not list or #q.choices<1 or #q.choices>3 then return false end
        local seen={}
        for _,id in ipairs(q.choices) do
          local entry=C.find(list,id)
          if not entry or seen[id] or (q.drop=="card" and Cards.owns(p,id)) or (q.drop=="trinket" and Trinkets.owns(p,id)) then return false end
          if q.kind=="boss" and (q.drop~="card" or entry.tier=="common" or entry.tier=="uncommon") then return false end
          seen[id]=true
        end
      elseif q.stage=="level" then
        if q.levels<1 or type(q.levelOptions)~="table" or #q.levelOptions~=3 then return false end
        local seen={}
        for _,id in ipairs(q.levelOptions) do if not C.find(R.levelUpgrades,id) or seen[id] then return false end;seen[id]=true end
      elseif q.stage=="skill" then
        if type(q.skillOptions)~="table" or #q.skillOptions<1 then return false end
        for _,id in ipairs(q.skillOptions) do if not A.learnEntry(p,id) or A.find(p,id) then return false end end
      elseif q.stage~="done" or q.levels~=0 then return false end
    end
  end
  return true
end
S.valid=valid
local function read(path)
  local bytes=love.filesystem.read(path); local d=Codec.decode(bytes)
  local ok,good=pcall(valid,d);if ok and good then return d,bytes end
end
function S.load()
  local data=read("progress_v09.df2") or read("progress_v09.backup.df2")
  if data then return data end
  -- Copy v0.7/v0.8 progress to a separate v0.9 save; keep the old files intact.
  for _,path in ipairs({"progress_v07.df2","progress_v07.backup.df2"}) do
    local old=Codec.decode(love.filesystem.read(path))
    if type(old)=="table" and old.version==7 and validProfile(old) then
      local ok,new=pcall(function()
        old.version=9
        if old.run then
          local r=old.run;r.version=9
          if r.battle then
            local b,p=r.battle,r.player
            b.energy=math.min(A.energyLimit(p.class),math.max(0,b.energy))
            for id,n in pairs(b.cooldowns) do local a=A.find(p,id);b.cooldowns[id]=a and math.min(n,a.cd) or nil end
            if b.phase=="rolled" and b.roll then
              local a=A.find(p,b.roll.action);b.energy=math.max(b.energy,a.cost)
            elseif b.selected then
              local a=A.find(p,b.selected);if not a or b.energy<a.cost or (b.cooldowns[b.selected] or 0)>0 then b.selected=nil end
            end
          end
        end
        return old
      end)
      if ok then local check,good=pcall(valid,new);if check and good then return new end end
    end
  end
  -- New combat/equipment rules invalidate active 0.1–0.3 runs; preserve permanent progress.
  for _,path in ipairs({"progress_v06.df2","progress_v06.backup.df2","progress_v05.df2","progress_v05.backup.df2","progress_v04.df2","progress_v04.backup.df2","progress_v03.df2","progress_v03.backup.df2","progress_v02.df2","progress_v02.backup.df2","progress.df2","progress.backup.df2"}) do
    local old=Codec.decode(love.filesystem.read(path))
    if type(old)=="table" and (old.version==1 or old.version==2 or old.version==3 or old.version==4 or old.version==5 or old.version==6) and validProfile(old) then
      old.profile.specials=old.profile.specials or 0;old.profile.packs=old.profile.packs or 0;old.profile.events=old.profile.events or 0
      if not C.find(C.skins,old.settings.skin) then old.settings.skin="default" end
      Progress.normalize(old.profile);old.settings.speed=({[1]=true,[1.5]=true,[2]=true})[old.settings.speed] and old.settings.speed or 1;if type(old.settings.sound)~="boolean" then old.settings.sound=true end
      return {version=9,profile=old.profile,settings=old.settings}
    end
  end
  return {version=9,profile=R.profile(),settings={lang="en",fullscreen=false,skin="default",speed=1,sound=true}}
end
function S.write(data)
  local ok,encoded=pcall(Codec.encode,data)
  local validOK,good=pcall(valid,data);if not ok or not validOK or not good then return false end
  local _,old=read("progress_v09.df2")
  if old and not love.filesystem.write("progress_v09.backup.df2",old) then return false end
  return love.filesystem.write("progress_v09.df2",encoded)==true
end
return S
