require("common")

local hurtSounds = {}

function loadSound()
  audio.whirr = love.audio.newSource("sfx/whirring-boosted.wav", "stream")
  audio.fired = love.audio.newSource("sfx/fired.wav", "static")
  audio.hurt1 = love.audio.newSource("sfx/hurt.wav", "static")
  audio.hurt2 = love.audio.newSource("sfx/hurt2.wav", "static")
  audio.shipSpawned = love.audio.newSource("sfx/ship_spawned.wav", "static")
  audio.button_hover = love.audio.newSource("sfx/button_hover.wav", "static")
  audio.button_select = love.audio.newSource("sfx/button_select.wav", "static")
  audio.game_over = love.audio.newSource("sfx/game_over.wav", "static")
  audio.imminent_disaster = love.audio.newSource("sfx/imminent_disaster.wav", "static")
  audio.whirr:setLooping(true)

  table.insert(hurtSounds, audio.hurt1)
  table.insert(hurtSounds, audio.hurt2) -- two sounds for variety (just one gets annoying)
end

function playSound(sound)
  sound:stop()
  sound:play()
end

function playHurtSound()
  hurtSounds[love.math.random(1, 2)]:play()
end

function updateSound()
  if playShootAnimation then
    audio.fired:play()
  end
  if isPanning then
    audio.whirr:play()
  else
    audio.whirr:pause()
  end
end
