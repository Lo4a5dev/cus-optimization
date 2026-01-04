function DrawGenericText(text, x, y)
    SetTextFont(4) 
    SetTextProportional(1)
    SetTextScale(0.0, 0.5)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end


local isMenuOpen = false
local currentLevel = 0


RegisterCommand('opt', function()
    isMenuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open" })
end)


Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)
    
        if not isMenuOpen and IsNuiFocused() then
            SetNuiFocus(false, false)
        end
    end
end)

RegisterNUICallback('exitMenu', function(data, cb)
    isMenuOpen = false
    SetNuiFocus(false, false) 
    cb('ok')
end)

RegisterNUICallback('previewSettings', function(data, cb)
    local level = tonumber(data.level)
    
    if level == 0 then 
        RopeDrawShadowEnabled(true)
        CascadeShadowsSetEntityTrackerScale(1.0)
        SetFlashLightFadeDistance(10.0)
        SetLightsCutoffDistanceTweak(1.0)
      
        OverrideLodscaleThisFrame(1.0)
        print("Profile: Standard Applied")

    elseif level == 1 then 
        RopeDrawShadowEnabled(false)
        CascadeShadowsSetEntityTrackerScale(0.5) 
        SetFlashLightFadeDistance(5.0)
        SetLightsCutoffDistanceTweak(0.8)
        OverrideLodscaleThisFrame(0.8) 
        ClearAllBrokenGlass()
        print("Profile: Balanced Applied")

    elseif level == 2 then 
        RopeDrawShadowEnabled(false)
        CascadeShadowsSetEntityTrackerScale(0.0)
        CascadeShadowsClearShadowSampleType()
        SetFlashLightFadeDistance(0.0)
        SetLightsCutoffDistanceTweak(0.0)
        OverrideLodscaleThisFrame(0.4) 
        DisableOcclusionThisFrame()
        ClearAllBrokenGlass()
        ClearAllHelpMessages()
        print("Profile: Ultra Applied")
    end
    
    cb('ok')
end)


Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if isMenuOpen then
            local fps = math.floor(1.0 / GetFrameTime())
            SendNUIMessage({
                action = "updateStats",
                fps = fps,
                ping = 10 
            })
        end
    end
end)

RegisterNUICallback('purgeMemory', function(data, cb)
    collectgarbage("collect") 
    print("Memory Purge Complete")
    cb('ok')
end)

local isPreviewing = false
local maxFPSReached = 0

RegisterNUICallback('startPreview', function(data, cb)
    if isPreviewing then return end
    isPreviewing = true
    maxFPSReached = 0
    
   
    SendNUIMessage({ action = "close" }) 
    SetNuiFocus(false, false)
    
    local stops = {
        { pos = vector3(150.0, -1000.0, 60.0), look = vector3(190.0, -930.0, 30.0), w = 'EXTRASUNNY', t = 12, label = "CITY CENTER" },
        { pos = vector3(-350.0, -1100.0, 50.0), look = vector3(-365.0, -1175.0, 25.0), w = 'RAIN', t = 20, label = "DOWNTOWN" }
    }
    
    local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 1000, true, true)
    
    for _, stop in ipairs(stops) do
        SetWeatherTypeNowPersist(stop.w)
        NetworkOverrideClockTime(stop.t, 0, 0)
        
        local start = GetGameTimer()
        while GetGameTimer() < start + 5000 do
            Wait(0)
            local fps = math.ceil(1.0 / GetFrameTime())
            if fps > maxFPSReached then maxFPSReached = fps end
            
            SetCamCoord(cam, stop.pos.x, stop.pos.y, stop.pos.z)
            PointCamAtCoord(cam, stop.look.x, stop.look.y, stop.look.z)
            
            DrawGenericText("~b~TESTING:~w~ " .. stop.label, 0.5, 0.82)
            DrawGenericText("~g~MAX FPS:~w~ " .. maxFPSReached, 0.5, 0.85)
        end
        DoScreenFadeOut(500) Wait(600) DoScreenFadeIn(500)
    end

   
    DoScreenFadeOut(500)
    Wait(1000)
    
    RenderScriptCams(false, false, 0, true, true)
    DestroyCam(cam, false)
    ClearWeatherTypePersist()
    NetworkClearClockTimeOverride()
    
    Wait(500)
    DoScreenFadeIn(1000)
    Wait(1000) 


    SendNUIMessage({ action = "showResults", maxFps = maxFPSReached })
    
    isPreviewing = false
    cb('ok')
end)