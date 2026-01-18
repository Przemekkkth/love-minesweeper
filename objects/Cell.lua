Cell = Object:extend()

function Cell:new()
    --self.states = {Hidden = 0, Revealed = 1, Flagged = 2}
    self.state = CELL_STATES.Hidden
    self.visual = {
        x = 0,
        y = 0,
        background = {x = 0, y = 0, size = CELL_SIZE, color = CELL_HIDDEN_COLOR},
        mine = {x = 0, y = 0, size = CELL_SIZE},
        flag = {x = 0, y = 0, size = CELL_SIZE}
    }
    self.mined = false
    self.adjacentCount = 0
end

function Cell:draw()
    local x = self.visual.x
    local y = self.visual.y
    local s = CELL_SIZE
    local o = 5

    love.graphics.setColor(self.visual.background.color)
    love.graphics.rectangle('fill', x, y, s, s)
    love.graphics.setColor(CELL_OUTLINE_COLOR)
    love.graphics.rectangle('line', x, y, s, s)

    if self.state == CELL_STATES.Flagged then
        love.graphics.setColor(CELL_FLAG_COLOR)
        love.graphics.polygon('fill', {x+s/2,y+o,  x+o,y+s-o,  x+s-o,y+s-o})
    elseif self.state == CELL_STATES.Revealed then
        if self.mined then
            love.graphics.setColor(CELL_MINE_COLOR)
            love.graphics.circle('fill', x + s / 2, y + s / 2, s / 2 - o, s / 2 - o)
        elseif self.adjacentCount > 0 then
            love.graphics.setColor(CELL_TEXT_COLOR)
            love.graphics.setFont(DEFAULT_FONT)
            local font = love.graphics.getFont()
            local font_width = font:getWidth(self.adjacentCount)
            love.graphics.print(self.adjacentCount, x + font_width / 2, y, 0, 1, 1)
        end
    end

    love.graphics.setColor(1,1,1)
end