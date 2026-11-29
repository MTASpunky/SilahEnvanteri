local screenW, screenH = guiGetScreenSize()
local panelData = {}

function showPanel(data)
    panelData = data
    addEventHandler("onClientRender", root, renderPanel)
    showCursor(true)
end

function hidePanel()
    removeEventHandler("onClientRender", root, renderPanel)
    showCursor(false)
end

function renderPanel()
    local panelW, panelH = 450, 400 -- Genişlik arttırıldı
    local panelX, panelY = (screenW-panelW)/2, (screenH-panelH)/2
    
    -- Arkaplan
    dxDrawRectangle(panelX, panelY, panelW, panelH, tocolor(40, 40, 50, 230))
    dxDrawRectangle(panelX, panelY, panelW, 40, tocolor(30, 100, 200, 255))

    -- Başlık
    dxDrawText(panelData.targetName.." - Silah Envanteri", panelX, panelY, panelX+panelW, panelY+40, tocolor(255, 255, 255), 1.2, "default-bold", "center", "center")

    -- Silah listesi
    local startY = panelY + 50
    if #panelData.weapons == 0 then
        dxDrawText("Silah bulunamadı", panelX, startY, panelX+panelW, startY+30, tocolor(255, 100, 100), 1, "default-bold", "center", "center")
    else
        for i, weapon in ipairs(panelData.weapons) do
            local rowY = startY + ((i-1) * 35)
            local rowColor = i % 2 == 0 and tocolor(50, 50, 60, 180) or tocolor(60, 60, 70, 180)
            dxDrawRectangle(panelX+20, rowY, panelW-40, 30, rowColor)
            
            -- Silah bilgisi
            dxDrawText("• "..weapon.name, panelX+25, rowY, panelX+panelW-180, rowY+30, tocolor(255, 255, 255), 0.9, "default", "left", "center")
            dxDrawText(weapon.ammo.." mermi", panelX+panelW-180, rowY, panelX+panelW-100, rowY+30, tocolor(100, 255, 100), 0.9, "default", "right", "center")
            
            -- Silahı Sil butonu
            local btnX = panelX + panelW - 90
            if isCursorOnButton(btnX, rowY, 70, 30) then
                dxDrawRectangle(btnX, rowY, 70, 30, tocolor(200, 60, 60, 220))
            else
                dxDrawRectangle(btnX, rowY, 70, 30, tocolor(180, 50, 50, 220))
            end
            dxDrawText("Sil", btnX, rowY, btnX+70, rowY+30, tocolor(255, 255, 255), 0.9, "default-bold", "center", "center")
        end
    end

    -- Kapat butonu
    local closeBtnY = panelY + panelH - 45
    if isCursorOnButton(panelX+panelW/2-50, closeBtnY, 100, 35) then
        dxDrawRectangle(panelX+panelW/2-50, closeBtnY, 100, 35, tocolor(180, 60, 60, 220))
    else
        dxDrawRectangle(panelX+panelW/2-50, closeBtnY, 100, 35, tocolor(150, 50, 50, 220))
    end
    dxDrawText("KAPAT", panelX+panelW/2-50, closeBtnY, panelX+panelW/2+50, closeBtnY+35, tocolor(255, 255, 255), 1, "default-bold", "center", "center")
end

function isCursorOnButton(x, y, w, h)
    if not isCursorShowing() then return false end
    local mx, my = getCursorPosition()
    mx, my = mx * screenW, my * screenH
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

addEventHandler("onClientClick", root, function(btn, state)
    if btn == "left" and state == "down" then
        local panelW, panelH = 450, 400
        local panelX, panelY = (screenW-panelW)/2, (screenH-panelH)/2
        
        -- Kapat butonu kontrolü
        local closeBtnY = panelY + panelH - 45
        if isCursorOnButton(panelX+panelW/2-50, closeBtnY, 100, 35) then
            hidePanel()
            return
        end
        
        -- Silah silme butonları kontrolü
        if panelData.weapons then
            for i, weapon in ipairs(panelData.weapons) do
                local rowY = panelY + 50 + ((i-1) * 35)
                local btnX = panelX + panelW - 90
                if isCursorOnButton(btnX, rowY, 70, 30) then
                    triggerServerEvent("removeWeaponFromPlayer", localPlayer, panelData.targetPlayer, weapon.slot)
                    return
                end
            end
        end
    end
end)

addEvent("showPolicePanel", true)
addEventHandler("showPolicePanel", root, showPanel)

addEvent("updatePolicePanel", true)
addEventHandler("updatePolicePanel", root, function(weapons)
    panelData.weapons = weapons
end)