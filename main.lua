local Save=require("game.core.save")
local UI=require("game.ui.ui")
local Screens=require("game.ui.screens")
local Game={screen="menu",classID="warrior",mode="campaign",diceID="standard"}
function Game:save()
  self.saveError=not Save.write(self.data)
end
function Game:go(screen)
  self.screen=screen; self.selectedDie=nil; UI.focus=0; UI.buttons={}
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
function love.draw()
  UI.begin(); Screens.draw(Game); UI.finish()
end
function love.mousepressed(x,y,button)
  if button==1 then UI.click(x,y) end
end
function love.keypressed(key)
  if key=="f11" then Game:fullscreen(); return end
  UI.key(key)
end
function love.quit() if Game.data then Game:save() end end
