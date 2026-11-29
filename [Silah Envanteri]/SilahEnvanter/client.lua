local screenW, screenH = guiGetScreenSize()
local panelVisible = false
local playerWeapons = {}

function togglePanel(show, weapons)
    panelVisible = show
    if show then
        playerWeapons = weapons or {}
        addEventHandler("onClientRender", root, drawPanel)
    else
        removeEventHandler("onClientRender", root, drawPanel)
    end
    showCursor(show)
end

function drawPanel()
    -- Arkaplan
    dxDrawRectangle(screenW*0.35, screenH*0.25, screenW*0.3, screenH*0.5, tocolor(30, 30, 40, 220))
    
    -- Başlık
    dxDrawRectangle(screenW*0.35, screenH*0.25, screenW*0.3, 40, tocolor(70, 130, 200, 255))
    dxDrawText("🔫 Silah Envanteri", screenW*0.35, screenH*0.25, screenW*0.65, screenH*0.29, tocolor(255,255,255), 1.2, "default-bold", "center", "center")
    
    -- Silah listesi
    if #playerWeapons == 0 then
        dxDrawText("❌ Silah bulunamadı!", screenW*0.35, screenH*0.35, screenW*0.65, screenH*0.4, tocolor(255,100,100), 1.3, "default-bold", "center", "center")
    else
        local startY = screenH*0.32
        for i, weapon in ipairs(playerWeapons) do
            local rowColor = i%2 == 0 and tocolor(50,50,60,180) or tocolor(60,60,70,180)
            dxDrawRectangle(screenW*0.37, startY, screenW*0.26, 35, rowColor)
            
            local weaponName = getWeaponNameFromID(weapon.silah) or "Bilinmeyen"
            dxDrawText("• "..weaponName, screenW*0.38, startY, screenW*0.6, startY+35, tocolor(255,255,255), 1, "clear", "left", "center")
            dxDrawText(weapon.mermi.." mermi", screenW*0.6, startY, screenW*0.62, startY+35, tocolor(100,255,100), 1, "clear", "right", "center")
            
            startY = startY + 40
        end
    end
    
    -- Kapat butonu
    if isCursorOnButton(screenW*0.45, screenH*0.7, screenW*0.1, 35) then
        dxDrawRectangle(screenW*0.45, screenH*0.7, screenW*0.1, 35, tocolor(180,60,60,220))
    else
        dxDrawRectangle(screenW*0.45, screenH*0.7, screenW*0.1, 35, tocolor(150,50,50,220))
    end
    dxDrawText("Kapat", screenW*0.45, screenH*0.7, screenW*0.55, screenH*0.735, tocolor(255,255,255), 1, "default-bold", "center", "center")
end

function isCursorOnButton(x,y,w,h)
    if not isCursorShowing() then return false end
    local mx,my = getCursorPosition()
    mx,my = mx*screenW, my*screenH
    return mx >= x and mx <= x+w and my >= y and my <= y+h
end

-- Tırnak işareti (") tuşu kontrolü - DÜZELTİLDİ
bindKey("'", "down", function() -- Türkçe Q klavyede " işareti için ' kullanıyoruz
    if not panelVisible then
        triggerServerEvent("requestWeapons", localPlayer)
        togglePanel(true)
    else
        togglePanel(false)
    end
end)

addEvent("updateWeapons", true)
addEventHandler("updateWeapons", root, function(weapons)
    playerWeapons = weapons or {}
end)

addEventHandler("onClientClick", root, function(btn, state)
    if panelVisible and btn == "left" and state == "down" and isCursorOnButton(screenW*0.45, screenH*0.7, screenW*0.1, 35) then
        togglePanel(false)
    end
end)