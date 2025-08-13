local logs = {}
local imageFiles = {"1.png", "2.png", "3.png", "4.png"}

local images = {}

local selectedBlocks = {}

local function log(msg)
    table.insert(logs, msg)
    if #logs > 10 then
        table.remove(logs, 1)
    end
end

function love.load()
    -- Tamanho dos blocos
    blockW, blockH = 100, 100

    -- Dimensões da grade
    cols, rows = 4, 2

    -- Posição inicial
    startX, startY = 100, 100

    for i, filename in ipairs(imageFiles) do
        images[i] = love.graphics.newImage(filename)
    end

    genBlocks()
    assignImagesTwiceToBlocks()

    log("Jogo iniciado!")
end

function genBlocks()
    allBlocksPositions = {}
    for row = 0, rows - 1 do
        for col = 0, cols - 1 do
            local x = startX + col * blockW
            local y = startY + row * blockH
            table.insert(allBlocksPositions, {
                x = x,
                y = y,
                w = blockW,
                h = blockH,
                imageIndex = nil,
                showImage = false
            })
        end
    end
end

function assignImagesTwiceToBlocks()
    local availableBlocks = {}
    for i = 1, #allBlocksPositions do
        allBlocksPositions[i].imageIndex = nil
        table.insert(availableBlocks, i)
    end

    for imageIndex = 1, #images do
        for repeatCount = 1, 2 do
            if #availableBlocks == 0 then
                return
            end

            local randPos = love.math.random(1, #availableBlocks)
            local blockIndex = availableBlocks[randPos]

            allBlocksPositions[blockIndex].imageIndex = imageIndex
            table.remove(availableBlocks, randPos)
        end
    end
end

function love.draw()
    love.graphics.setColor(1, 1, 1)

    for i, block in ipairs(allBlocksPositions) do
        love.graphics.rectangle("fill", block.x, block.y, block.w, block.h)
        love.graphics.setColor(0, 0, 0)
        love.graphics.rectangle("line", block.x, block.y, block.w, block.h)
        love.graphics.setColor(1, 1, 1)

        if block.showImage and block.imageIndex then
            local img = images[block.imageIndex]
            local drawX = block.x + (block.w - 64) / 2
            local drawY = block.y + (block.h - 64) / 2
            love.graphics.draw(img, drawX, drawY)
        end
    end

    love.graphics.setColor(1, 1, 1)
    local startLogY = 20
    for i, msg in ipairs(logs) do
        love.graphics.print(msg, 10, startLogY + (i - 1) * 18)
    end
end

function love.mousepressed(mx, my, button)
    if button == 1 then
        for i, block in ipairs(allBlocksPositions) do
            if mx >= block.x and mx <= block.x + block.w and my >= block.y and my <= block.y + block.h then

                block.showImage = not block.showImage

                if block.showImage then
                    selectedBlocks[i] = true

                    local selectedIndices = {}
                    for idx in pairs(selectedBlocks) do
                        table.insert(selectedIndices, idx)
                    end
                    if #selectedIndices == 2 then
                        local b1 = allBlocksPositions[selectedIndices[1]]
                        local b2 = allBlocksPositions[selectedIndices[2]]

                        if b1.imageIndex == b2.imageIndex then
                            selectedBlocks = {}
                        else

                            love.timer.sleep(0.5)
                            b1.showImage = false
                            b2.showImage = false
                            selectedBlocks = {}
                            for i, block in ipairs(allBlocksPositions) do
                                block.showImage = false
                            end
                        end
                    end
                else
                    selectedBlocks[i] = nil
                    log("Bloco (" .. i .. ") desmarcado")
                end

                break
            end
        end
    end
end

