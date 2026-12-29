local Save=require("game.core.save")
local UI=require("game.ui.ui")
local Screens=require("game.ui.screens")
local R=require("game.core.run")
local SFX=require("game.core.sfx")
local Replay=require("game.core.replay")
local Dice=require("game.ui.dice3d")
local Achievements=require("game.core.achievements")
local EC=require("game.data.enemy_combat")
local Game={screen="menu",classID="warrior",mode="campaign"}
function Game:save()
  self.saveError=not Save.write(self.data)
end
function Game:go(screen)
  self.screen=screen; self.seedEditing=nil; if love.keyboard and love.keyboard.setTextInput then love.keyboard.setTextInput(false) end; self.replaceOffer=nil; self.replacePack=nil; self.replaceReward=nil; self.inventory=nil; self.anim=nil;self.logOpen=nil;self.rewardClock=nil; UI.focus=0; UI.buttons={}
  if self.data then self:save() end
end
function Game:fullscreen()
  local want=not self.data.settings.fullscreen
  if love.window.setFullscreen(want,"desktop") then self.data.settings.fullscreen=want; self:save() end
end
function love.load()
  math.randomseed(os.time())
  Game.data=Save.load()
  UI.init()
  if Game.data.settings.fullscreen then love.window.setFullscreen(true,"desktop") end
  if love.filesystem.getInfo("assets/gfx/icon.png") then
    local ok,icon=pcall(love.image.newImageData,"assets/gfx/icon.png")
    if ok then pcall(love.window.setIcon,icon) end
  end
end
function Game:animate(kind,duration,after)
  if self.anim then return false end
  self.anim={kind=kind,t=0,duration=duration,after=after}
  if kind=="dice" or kind=="event" then SFX.dice(Achievements.skin(self.data).id,self.data.settings) end
  UI.focus=0;UI.buttons={}
  return true
end
function love.update(dt)
  Game.visualTime=(Game.visualTime or 0)+dt
  local a=Game.anim;local speed=Game.data.settings.speed or 1
  if a and a.pause and a.pause>0 then
    a.pause=math.max(0,a.pause-dt*speed)
    return
  end
  if a then
    a.t=a.t+dt*speed
    if a.kind=="dice" or a.kind=="event" then
      local r=Game.data.run;local p=r.player
      local value=a.kind=="event" and r.event.roll or r.battle.roll.attack
      local guard=a.kind=="dice" and not a.reroll and p.defDie>0
      if a.t>=Dice.land and not a.maxSound then a.maxSound=true;if value==p.die then SFX.play("dice_maximum",Game.data.settings) end end
      if guard and a.t>=Dice.duration and not a.guardSound then a.guardSound=true;SFX.dice("guard",Game.data.settings) end
      if guard and a.t>=Dice.duration+Dice.land and not a.guardMaxSound then a.guardMaxSound=true;if r.battle.roll.defense==p.defDie then SFX.play("dice_maximum",Game.data.settings) end end
    elseif a.kind=="combat" and a.replay then
      local stage,index,t=Replay.current(a)
      if index~=a.stageIndex then
        a.stageIndex=index;a.hitSound=false;a.blockSound=false;a.enemyMaxSound=false
        if stage.event and stage.event.roll then SFX.dice(EC.materials[stage.event.id] or "enemy",Game.data.settings) end
      end
      if stage.event and stage.event.roll and t>=Dice.land and not a.enemyMaxSound then
        a.enemyMaxSound=true;if stage.event.roll==stage.event.die then SFX.play("dice_maximum",Game.data.settings) end
      end
      if stage.kind=="player" and t>=.20 and not a.hitSound then a.hitSound=true;a.pause=.020;SFX.play("hit",Game.data.settings)
      elseif stage.event and stage.event.roll and t>=Replay.impactTime and not a.hitSound then
        a.hitSound=true
        if (stage.event.blocked or 0)>0 then SFX.play("block",Game.data.settings)
        elseif (stage.event.damage or 0)>0 then a.pause=.024;SFX.play("hit",Game.data.settings) end
      end
    end
    if a.t>=a.duration then Game.anim=nil;UI.buttons={};if a.after then a.after() end end
    return
  end
  local r=Game.data.run
  if Game.screen=="run" and r and r.screen=="reward" and r.reward.stage=="done" and not Game.inventory then
    Game.rewardClock=(Game.rewardClock or 0)+dt*speed
    if Game.rewardClock>=1.15 then R.reward(r);Game.rewardClock=nil;Game:save();UI.buttons={};UI.focus=0 end
  else Game.rewardClock=nil end
end
function love.draw()
  UI.begin(); Screens.draw(Game); UI.finish()
end
function love.mousepressed(x,y,button)
  if button==1 and not Game.anim then UI.click(x,y) end
end
function love.keypressed(key)
  if key=="f11" then Game:fullscreen(); return end
  if Game.seedEditing then
    if key=="backspace" then Game.seedText=(Game.seedText or ""):sub(1,-2)
    elseif key=="return" or key=="escape" then Game.seedEditing=nil;love.keyboard.setTextInput(false) end
    return
  end
  if not Game.anim then UI.key(key) end
end
function love.textinput(value)
  if Game.seedEditing and value:match("^[%w_ %-]+$") then Game.seedText=((Game.seedText or "")..value):sub(1,24) end
end
function love.wheelmoved(x,y) if not Game.anim and y~=0 then Screens.wheel(Game,y) end end
function love.quit() if Game.data then Game:save() end end
