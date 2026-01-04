local playerData = {}


Citizen.CreateThread(function()
    local content = LoadResourceFile(GetCurrentResourceName(), "data.json")
    if content then
        playerData = json.decode(content)
    end
end)

RegisterServerEvent('opt:saveData')
AddEventHandler('opt:saveData', function(level)
    local src = source
    local identifier = GetPlayerIdentifier(src, 0)
    playerData[identifier] = level
    SaveResourceFile(GetCurrentResourceName(), "data.json", json.encode(playerData), -1)
end)


AddEventHandler('playerConnecting', function()
    local src = source
    local identifier = GetPlayerIdentifier(src, 0)
    local level = playerData[identifier] or 0
    TriggerClientEvent('opt:loadClientData', src, level)
end)