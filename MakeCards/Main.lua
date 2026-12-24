local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GlobalFunctions = ReplicatedStorage["shared/network@GlobalFunctions"]
local GlobalEvents = ReplicatedStorage["shared/network@GlobalEvents"]

local HttpService = game:GetService("HttpService")

-- Card creation

local function printBlank(cardType)
    local Event = GlobalFunctions.PrintBlankCard
    local Thread = coroutine.running()
    local Answered = false

    local connection
    connection = Event.OnClientEvent:Connect(
        function(arg1, arg2, arg3)

            Answered = true
            connection:Disconnect()

            if type(arg3) ~= "table" or not arg3.ok then
		        task.spawn(Thread, nil)
	        end

            task.spawn(Thread, arg3)

        end
    )

    Event:FireServer(
        0,
        cardType
    )

    task.delay(
        5,
        function()
            if not Answered then
                connection:Disconnect()
                task.spawn(Thread, nil)
            end
        end
    )


    return coroutine.yield()
end

local function checkName(name)
    local Event = GlobalFunctions.CheckCardName
    Event:FireServer(
        0,
        name
    )
end

local function saveCard(name, stamp, art)
    local Event = GlobalEvents.SaveCardProgress
    Event:FireServer(
        "roll",
        name,
        stamp,
        art
    )
end

-- Must be called after saving, because the card cannot be changed after the attack selection
local function rollAttack(cardType, name, art)
    local Event = GlobalFunctions.RollCardAttack
    Event:FireServer(
        0,
        cardType,
        nil,
        name,
        art
)
end

local function finishCard(name, stamp, art)
    local Event = GlobalFunctions.FinishCard
    local Thread = coroutine.running()
    local Answered = false

    local connection
    connection = Event.OnClientEvent:Connect(
        function(arg1, arg2, arg3)

            Answered = true
            connection:Disconnect()

            if type(arg3) ~= "table" or not arg3.ok or type(arg3.card) ~= "table" then
		        task.spawn(Thread, nil)
	        end
            
            task.spawn(Thread, arg3.card) 

        end
    )

    Event:FireServer(
        0,
        name,
        stamp,
        art
    )

    task.delay(
        5,
        function()
            if not Answered then
                connection:Disconnect()
                task.spawn(Thread, nil)
            end
        end
    )

    return coroutine.yield()
end

local function loadCard()
    local Event = GlobalFunctions.LoadCarriedCard
    Event:FireServer(
        0
    )
end

local function printCard(cardType, normal, fullArt)
    local ex = false

    -- IDK, placeholder vars
    local name = ""
    local stamp = 50
    local art = ""


    blank = printBlank(cardType)
    task.wait(0.1)

    if blank.finish then
        if blank.finish == "fullArt" or blank.finish == "fullArtEx" then
            name = fullArt.name
            art = fullArt.art
            if blank.finish == "fullArtEx" then
                stamp = fullArt.stampEx
            else 
                stamp = fullArt.stamp
            end
        else
            name = normal.name
            art = normal.art
            if blank.finish == "ex" then
                stamp = normal.stampEx
            else 
                stamp = normal.stamp
            end
        end
    else
        name = normal.name
        art = normal.art
        stamp = normal.stamp
    end

    checkName(name)
    task.wait(0.1)
    saveCard(name, stamp, art)
    task.wait(0.1)
    rollAttack(cardType, name, art)
    task.wait(0.1)
    card = finishCard(name, stamp, art)
    print(HttpService:JSONEncode(card))
    task.wait(0.5)
    loadCard()

    return card
end

local function deleteCard(id)
    local Event = GlobalFunctions.DeleteCards

    print("deleting: " .. id)

    Event:FireServer(
        0,
        {
            id
        }
    )
end

local undesiredFinishes = {
    nil,
    "reverseHolo",
    "holo"
}

-- by now it only deletes no ex or full art cards, but lately I'll do it more customizable and also check for rare attacks
local function autoDelete(card)
    if table.find(undesiredFinishes, card.finish) then
        deleteCard(card.id)
    end
end

local function printLoop(cardType, normal, fullArt)
    local Loop = true

    while Loop == true do
        print = printCard(cardType, normal, fullArt)
        task.wait(0.1)
        autoDelete(print)
        task.wait(0.1)
        if print.finish == "fullArt" or print.finish == "fullArtEx" then
            Loop = false
        end
    end
end

-- function to support small artists that I found :3 (None of them asked me to do this. I'm just trying to help the way I can)
local function likeCards(cardlist)
    local View = GlobalEvents.GalleryViewed
    local Like = GlobalFunctions.GalleryLike
    local Gallery = GlobalEvents.GalleryVisit

    Gallery:FireServer(
        true
    )

    for index, id in ipairs(cardlist) do
        Like:FireServer(
            index,
            id,
            true
        )

        View:FireServer(
            id,
            10,
            false
        )
        task.wait(0.1)
    end
end


-- Trading 
-- not implemented yet


-- Boosters
local function fastBuy(series, quantity)
    local buy = game:GetService("ReplicatedStorage")["shared/network@GlobalFunctions"].OpenCommunityBooster
    local x10 = quantity // 10
    local x1 = quantity %  10

    for i = 1, x10 do
        buy:FireServer(
            i,
            series,
            10,
            "buy"
        )
    end
    for i = 1, x1 do
        buy:FireServer(
            i,
            series,
            1,
            "buy"
        )
    end
end

-- Testing, since it has no UI atm

--[[
local likeList = {
    "5650858815_19", -- IDK
    "5650858815_13", -- IDK
    "3401172783_10", -- IDK
    "297849700_11", -- Laufe, by PattesKoftes
    "11254763280_29", -- Pomni, by Hades
    "11254763280_50", -- Power, by Hades
    "11254763280_49", -- Aura Farmer, by Hades
    "978663851_7" -- Capri by Nob0
}

likeCards(likeList)
]]

local Pomni = {}


local EvilPomni = {}
printLoop("Fire", Pomni, EvilPomni)
