local splash = {
    active = false,
    timer = 0,
    fade_in = 0.5,    -- время появления (сек)
    hold = 1.5,       -- время показа (сек)
    fade_out = 0.5,   -- время затухания (сек)
    bg_color = {238/255, 236/255, 237/255},  -- #eeeced
    logo = nil,
    on_done = nil
}


function splash.start(image_path, on_done_callback)
    splash.logo = love.graphics.newImage(image_path)
    splash.logo:setFilter("linear", "linear")
    splash.on_done = on_done_callback
    splash.timer = 0
    splash.active = true
end


function splash.skip()
    if not splash.active then return end
    splash.active = false
    
    -- Освобождаем текстуру логотипа из VRAM
    if splash.logo then
        splash.logo:release()
        splash.logo = nil
    end

    if splash.on_done then
        splash.on_done()
    end
end


function splash.update(dt)
    if not splash.active then return false end

    splash.timer = splash.timer + dt
    local total = splash.fade_in + splash.hold + splash.fade_out

    if splash.timer >= total then
        splash.skip()
    end

    return true -- возвращает true, пока заставка идёт
end


function splash.draw()
    if not splash.active or not splash.logo then return false end

    -- Расчёт прозрачности (alpha)
    local alpha = 1
    if splash.timer < splash.fade_in then
        alpha = splash.timer / splash.fade_in
    elseif splash.timer > splash.fade_in + splash.hold then
        local out_time = splash.timer - (splash.fade_in + splash.hold)
        alpha = math.max(0, 1 - (out_time / splash.fade_out))
    end

    -- Отрисовка фона
    love.graphics.clear(splash.bg_color)

    -- Масштабирование логотипа (чтобы не вылезал за 50% высоты экрана)
    local w, h = love.graphics.getDimensions()
    local lw, lh = splash.logo:getDimensions()
    local scale = math.min((h * 0.5) / lh, (w * 0.7) / lw, 1)

    love.graphics.setColor(1, 1, 1, alpha)
    love.graphics.draw(
        splash.logo,
        w * 0.5, h * 0.5,
        0,
        scale, scale,
        lw * 0.5, lh * 0.5
    )
    love.graphics.setColor(1, 1, 1, 1)

    return true
end


return splash
