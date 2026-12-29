local spawned = {}

local function loadModel(model)
    local hash = type(model) == 'number' and model or joaat(model)
    if not IsModelInCdimage(hash) then return nil end
    RequestModel(hash)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(hash) do
        if GetGameTimer() > timeout then return nil end
        Wait(0)
    end
    return hash
end

local function createClerk(index, data)
    if spawned[index] and DoesEntityExist(spawned[index]) then return end

    local model = loadModel(data.model)
    if not model then return end

    local ped = CreatePed(4, model, data.coords.x, data.coords.y, data.coords.z - 1.0, data.coords.w, false, false)
    if ped == 0 then return end

    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetPedCanRagdoll(ped, false)
    SetPedDiesWhenInjured(ped, false)
    SetPedCanPlayAmbientAnims(ped, true)
    SetPedCanPlayAmbientBaseAnims(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 46, true)
    SetPedSeeingRange(ped, 0.0)
    SetPedHearingRange(ped, 0.0)

    TaskStartScenarioInPlace(ped, data.scenario or 'WORLD_HUMAN_STAND_IMPATIENT', 0, true)
    SetModelAsNoLongerNeeded(model)

    spawned[index] = ped
end

local function removeClerk(index)
    local ped = spawned[index]
    if not ped or not DoesEntityExist(ped) then
        spawned[index] = nil
        return
    end

    DeleteEntity(ped)
    spawned[index] = nil
end

CreateThread(function()
    while true do
        local coords = GetEntityCoords(cache.ped)
        local sleep = 1200

        for i = 1, #Config.Clerks do
            local staff = Config.Clerks[i]
            local dist = #(coords - staff.coords.xyz)

            if dist <= Config.SpawnDistance then
                sleep = 300
                createClerk(i, staff)
            elseif dist >= Config.DespawnDistance then
                removeClerk(i)
            end
        end

        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    for index in pairs(spawned) do
        removeClerk(index)
    end
end)
