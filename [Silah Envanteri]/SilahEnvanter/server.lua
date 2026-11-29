function getPlayerWeapons(player)
    local silahlar = {}
    for slot = 0, 12 do
        local silah = getPedWeapon(player, slot)
        local mermi = getPedTotalAmmo(player, slot)
        if silah and silah ~= 0 and mermi > 0 then
            table.insert(silahlar, {silah = silah, mermi = mermi})
        end
    end
    return silahlar
end

addEvent("requestWeapons", true)
addEventHandler("requestWeapons", root, function()
    triggerClientEvent(client, "updateWeapons", client, getPlayerWeapons(client))
end)

addEventHandler("onPlayerWeaponSwitch", root, function()
    setTimer(function(player)
        triggerClientEvent(player, "updateWeapons", player, getPlayerWeapons(player))
    end, 100, 1, source)
end)