require("common")

function loadInput()
  cupid.input.bind("shoot", {"mouse:1"})
end

function getInput(dt)
  mouseX = love.mouse.getX()
  mouseY = love.mouse.getY()

  if cupid.input.pressed("shoot") and canShoot then
    playShootAnimation = true
    shooting = true
  end
end
