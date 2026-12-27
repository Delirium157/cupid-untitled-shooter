require("common")
require("scripts.sound")

local startButton = {
  x = 250, y = 150, w = 300, h = 60
}

local replayButton = {
  x = 250, y = 300, w = 300, h = 60
}

local visibleStartButtonBox = {
  x = startButton.x,
  y = startButton.y + 25,
  w = startButton.w,
  h = startButton.h
}

local visibleReplayButtonBox = {
  x = replayButton.x,
  y = replayButton.y + 25,
  w = replayButton.w,
  h = replayButton.h
}

local isMouseOnBox = false
local buttonColorIdle = {
  ["title"] = {1, 1, 1, 1},
  ["over"] = {153/255, 0, 48/255}
}

local buttonColorHover = {
  ["start"] = {111/255, 204/255, 230/255},
  ["replay"] = {15/255, 51/255, 25/255}
}

local buttonColor = buttonColorIdle["start"]

local buttonPressed = false
local whichPressed = nil -- 'start' or 'replay' or nil
local activeButton = nil
local timeTillStart = 1 -- wait 1 second b4 starting

function updateButtons(dt)
  activeButton = nil
  if cupid.pointInside(visibleStartButtonBox, mouseX, mouseY) and gamestate == "title" then
    activeButton = "start"
  end
  if cupid.pointInside(visibleReplayButtonBox, mouseX, mouseY) and gamestate == "over" then
    activeButton = "replay"
  end

  if activeButton then
    buttonColor = buttonColorHover[activeButton]
    if not isMouseOnBox then
      audio.button_hover:play()
    end
    isMouseOnBox = true
  else
    buttonColor = buttonColorIdle[gamestate]
    isMouseOnBox = false
  end

  if isMouseOnBox and cupid.input.pressed("shoot") then
    audio.button_select:play()
    buttonPressed = true
    whichPressed = activeButton
  end

  if buttonPressed then
    timeTillStart = timeTillStart - dt
  end
  if timeTillStart <= 0 then
    love.graphics.setBlendMode("alpha", "premultiplied")
    buttonPressed = false

    if whichPressed == "start" then
      gamestate = "main"
    elseif whichPressed == "replay" then
      reset()
    end
    timeTillStart = 1
  end
end

function drawTitleScreenButtons()
  love.graphics.setColor(buttonColor)
  love.graphics.rectangle("line", startButton.x, startButton.y + 25, startButton.w, startButton.h)
  love.graphics.print("Start", startButton.x + 70, startButton.y)
end

function drawEndScreenButtons()
  love.graphics.setColor(buttonColor)
  love.graphics.rectangle("line", replayButton.x, replayButton.y + 25, replayButton.w, replayButton.h)
  love.graphics.print("Retry", replayButton.x + 70, replayButton.y)
end
