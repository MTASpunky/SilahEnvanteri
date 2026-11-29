function isPlayerPolice(player)
    local account = getPlayerAccount(player)
    if not account or isGuestAccount(account) then return false end
    return isObjectInACLGroup("user." .. getAccountName(account), aclGetGroup("Polis"))
end

function getPlayerWeapons(player)
    local weapons = {}
    for slot = 0, 12 do
        local weaponID = getPedWeapon(player, slot)
        local ammo = getPedTotalAmmo(player, slot)
        if weaponID and weaponID ~= 0 and ammo > 0 then
            table.insert(weapons, {
                id = weaponID,
                ammo = ammo,
                name = getWeaponNameFromID(weaponID) or "Bilinmeyen Silah",
                slot = slot
            })
        end
    end
    return weapons
end

function removePlayerWeapon(polisOyuncu, hedefOyuncu, weaponSlot)
    local silahID = getPedWeapon(hedefOyuncu, weaponSlot)
    if silahID and silahID ~= 0 then
        local silahAdi = getWeaponNameFromID(silahID) or "Bilinmeyen Silah"
        takeWeapon(hedefOyuncu, silahID)
        
        -- Mesajlar
        local polisNick = getPlayerName(polisOyuncu)
        local hedefNick = getPlayerName(hedefOyuncu)
        
        -- 1) Silen polise özel
        outputChatBox("[#ff0000POLİS-#ffffff] "..hedefNick.." adlı oyuncunun "..silahAdi.." silahını sildiniz!", polisOyuncu, 255, 255, 255, true)
        
        -- 2) Silinen oyuncuya
        outputChatBox("[#ff0000POLİS-#ffffff] "..polisNick.." adlı polis sizin "..silahAdi.." silahınıza el koydu!", hedefOyuncu, 255, 255, 255, true)
        
        -- 3) Diğer polislere
        for _, player in ipairs(getElementsByType("player")) do
            if isPlayerPolice(player) and player ~= polisOyuncu then
                outputChatBox("[#ff0000POLİS-#ffffff] "..polisNick..", "..hedefNick.." adlı oyuncunun "..silahAdi.." silahını sildi!", player, 255, 255, 255, true)
            end
        end
        
        return true
    end
    return false
end

addEvent("removeWeaponFromPlayer", true)
addEventHandler("removeWeaponFromPlayer", root, function(hedefOyuncu, weaponSlot)
    if removePlayerWeapon(client, hedefOyuncu, weaponSlot) then
        triggerClientEvent(client, "updatePolicePanel", client, getPlayerWeapons(hedefOyuncu))
    end
end)

addCommandHandler("silahenvanteri", function(player, _, targetNick)
    if not isPlayerPolice(player) then
        outputChatBox("[-] #ffffffSadece polisler bu komutu kullanabilir!", player, 255, 0, 0, true)
        return
    end

    if not targetNick or targetNick:gsub(" ", "") == "" then
        outputChatBox("[#00ff00KULLANIM#ffffff] /silahenvanteri [nick]", player, 255, 255, 255, true)
        return
    end

    local targetPlayer = targetNick == getPlayerName(player) and player or getPlayerFromName(targetNick)
    if not targetPlayer then
        outputChatBox("[-] #ffffffOyuncu bulunamadı: "..targetNick, player, 255, 0, 0, true)
        return
    end

    triggerClientEvent(player, "showPolicePanel", player, {
        weapons = getPlayerWeapons(targetPlayer),
        targetName = getPlayerName(targetPlayer),
        targetPlayer = targetPlayer
    })
end)