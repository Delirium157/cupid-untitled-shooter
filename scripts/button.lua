require("common")
require("scripts.sound")

local startButton = {
  x = 250,
  y = 150,
  w = 300,
  h = 60
}

local visibleBox = {
  x = startButton.x,
  y = startButton.y + 25,
  w = startButton.w,
  h = startButton.h
}

local isMouseOnBox = false
local buttonColor = {1, 1, 1, 1}

local buttonPressed = false
local timeTillStart = 1 -- wait 1 second b4 starting

function updateButtons(dt)
  if cupid.pointInside(visibleBox, mouseX, mouseY) then
    buttonColor = {111/255, 204/255, 230/255}
    if not isMouseOnBox then
      audio.button_hover:play()
    end
    isMouseOnBox = true
  else
    buttonColor = {1, 1, 1, 1}
    isMouseOnBox = false
  end

  if isMouseOnBox and cupid.input.pressed("shoot") then
    audio.button_select:play()
    buttonPressed = true
  end

  if buttonPressed then
    timeTillStart = timeTillStart - dt
  end
  if timeTillStart <= 0 then 
    love.graphics.setBlendMode("alpha", "premultiplied")
    buttonPressed = false
    gamestate = "main"
  end
end

function drawButtons()
  love.graphics.rectangle("line", startButton.x, startButton.y + 25, startButton.w, startButton.h)
  love.graphics.setColor(buttonColor)
  love.graphics.print("Start", startButton.x + 70, startButton.y)
end
