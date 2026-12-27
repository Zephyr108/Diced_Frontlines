local Save=require("game.core.save")
local UI=require("game.ui.ui")
local Screens=require("game.ui.screens")
local Game={screen="menu",classID="warrior",mode="campaign"}
function Game:save()
  self.saveError=not Save.write(self.data)
end
function Game:go(screen)
  self.screen=screen; self.seedEditing=nil; if love.keyboard and love.keyboard.setTextInput then love.keyboard.setTextInput(false) end; self.replaceOffer=nil; self.replacePack=nil; self.replaceReward=nil; self.inventory=nil; self.anim=nil; UI.focus=0; UI.buttons={}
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
  UI.focus=0;UI.buttons={}
  return true
end
function love.update(dt)
  local a=Game.anim
  if not a then return end
  a.t=a.t+dt
  if a.t>=a.duration then
    Game.anim=nil;UI.buttons={}
    if a.after then a.after() end
  end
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
