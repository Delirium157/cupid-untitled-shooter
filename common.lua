cupid = require("cupid")

font = nil
gamestate = "title" -- "title", "main", "over"

-- a point at the origin that has to move around so enemies dont spawn out of bounds
MOVING_ORIGIN = {x = 0, y = 0}

images = {} -- store images
audio = {} -- store audio

CANVAS_WIDTH, CANVAS_HEIGHT = 2400, 1200 -- NOT screen width and height
CANVAS_LEFT_LIMIT, CANVAS_RIGHT_LIMIT = -1600, 0
CANVAS_UP_LIMIT, CANVAS_DOWN_LIMIT = -600, 0

canvas_pos = {-800, -300} -- initial position of canvas origin

-- cursor coordinates beyond which the 'camera' stars panning in that direction
leftPanThreshold = 150
rightPanThreshold = 800 - 150
upwardPanThreshold = 150
downwardPanThreshold = 600 - 150

panSpeed = 300
isPanning = false -- play a whirring sound if true
panDirection = { -- helps pan enemies and such around
  x = 0, -- values can be -1, 0, or 1
  y = 0
}

-- decide if mouse can shoot or not
canShoot = false -- set it to true at the beginning of love.update() and toggle off in other operations
shooting = false
playShootAnimation = false
shipsDestroyed = 0
best = 0


-- gonna need mouse position in different files
mouseX = 0
mouseY = 0

-- enemy spawning
spawnRange = { }
spawnRange.startX = MOVING_ORIGIN.x + (-800 + leftPanThreshold)
spawnRange.endX = MOVING_ORIGIN.x + (-CANVAS_LEFT_LIMIT - 150)
spawnRange.startY = MOVING_ORIGIN.y + (-300 + upwardPanThreshold)
spawnRange.endY = MOVING_ORIGIN.y + (-CANVAS_UP_LIMIT + 150)

-- damage accumulated in one frame
damageThisFrame = 0 -- reset to 0 at the beginning of each frame
MAX_HEALTH = 1000
health = MAX_HEALTH
MAX_HEALTHBAR_WIDTH = 800
healthBarWidth = MAX_HEALTHBAR_WIDTH
