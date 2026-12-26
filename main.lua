require("common")
require("scripts.background")
require("scripts.drawfunctions")
require("scripts.enemy_new")
require("scripts.input")
require("scripts.sound")
require("scripts.button")

-- images
local bg
local overlay
local crosshairEnabledImage, crosshairDisabledImage

--objects
local cursor

-- health and damage
local damageCooldown = 1

-- game over screen
local timeTillTextShown = 3
local best = 0
local gameOverAudioPlayed = false

function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  loadDrawItems()
  loadEnemy()
  loadSound()
  loadInput()
  font = love.graphics.newFont("font/game_over.ttf", 160)

  bg = getBackgroundStars()
  overlay = love.graphics.newImage("sprites/overlay.png")
  crosshairEnabledImage = love.image.newImageData("sprites/crosshair_shoot.png")
  crosshairDisabledImage = love.image.newImageData("sprites/crosshair_noShoot.png")

  best = cupid.load("best", 0)

  crosshairEnabled = love.mouse.newCursor(crosshairEnabledImage, 15, 15)
  crosshairDisabled = love.mouse.newCursor(crosshairDisabledImage, 15, 15)

  love.mouse.setCursor(crosshairDisabled)
  love.mouse.setPosition(400, 300)
end

local function updateMovingOrigin(dt)
  if isPanning then
    MOVING_ORIGIN.x = MOVING_ORIGIN.x + (panDirection.x * panSpeed * dt)
    MOVING_ORIGIN.y = MOVING_ORIGIN.y + (panDirection.y * panSpeed * dt)
  end
end

local function mainloop(dt)
  updateEnemy(dt)

  damageCooldown = damageCooldown - dt

  if damageThisFrame ~= 0 and damageCooldown <= 0 then
    health = health - damageThisFrame
    playHurtSound()
    healthBarWidth = health/MAX_HEALTH * MAX_HEALTHBAR_WIDTH
    damageCooldown = 1
  end

  if health <= MAX_HEALTH/5 then -- if health is 1/5th of max then ring alarms
    audio.imminent_disaster:play()
  end

  if health <= 0 then
    gamestate = "over"
    if shipsDestroyed > best then
      best = shipsDestroyed
      cupid.save("best", best)
    end
    love.graphics.setBlendMode("alpha")
  end

  damageThisFrame = 0

  drawUpdate(dt)
  updateSound()

  if not canShoot then love.mouse.setCursor(crosshairDisabled) else love.mouse.setCursor(crosshairEnabled) end
end

function updateTitleScreen(dt)
  updateButtons(dt)
end

function love.update(dt)
  cupid.update(dt)
  getInput(dt)

  canShoot = true
  if gamestate == "main" or gamestate == "title" then
    panBackground(dt)
    updateMovingOrigin(dt)
  end

  if gamestate == "main" then
    mainloop(dt)
  elseif gamestate == "title" then
    updateTitleScreen(dt)
  elseif gamestate == "over" then
    timeTillTextShown = timeTillTextShown - dt
    if audio.whirr:isPlaying() then audio.whirr:stop() end
    if not gameOverAudioPlayed then
      audio.game_over:play()
    end
    gameOverAudioPlayed = true
  end
end

function love.draw()
  love.graphics.clear(9/255, 6/255, 25/255)
  love.graphics.setBlendMode("alpha", "premultiplied")
  love.graphics.setColor(1, 1, 1, 1) -- prevent canvas tinting
  love.graphics.draw(bg, canvas_pos[1], canvas_pos[2])

  if gamestate == "main" then
    drawEnemy()
    drawMisc()
  elseif gamestate == "title" then
    drawTitleScreen()
  elseif gamestate == "over" then
    love.graphics.setColor(1,1,1,1)
    love.graphics.draw(overlay, 0, 0, 0, 800/32, 600/32)
    love.graphics.setFont(font)
    love.graphics.setColor(0, 0, 0)
    love.graphics.print("It's Over", 250, 30)
    if timeTillTextShown <= 0 then
      love.graphics.print("Here's how you did:", 150, 100)
      love.graphics.print("Ships Destroyed: "..tostring(shipsDestroyed), 150, 160)
      love.graphics.print("Best Score: "..tostring(best), 150, 220)
    end
  end
end
