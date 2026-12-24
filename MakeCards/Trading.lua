-- Temporary file only for testing
-- Too lazy to do it now

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GlobalFunctions = ReplicatedStorage["shared/network@GlobalFunctions"]
local GlobalEvents = ReplicatedStorage["shared/network@GlobalEvents"]

local HttpService = game:GetService("HttpService")








local TradeHall = require(ReplicatedStorage.Common.world["trade-hall"])
local DecodeStallListings = require(ReplicatedStorage.Common.data.trade).decodeStallListings


local Users = {}

local function localSearch()
	print("searching")

	if Users ~= {} then
		Users = {}
		print("table cleared")
	end

    for stall = 1, 30 do
    	local number = TradeHall.tradeSearchAttribute(stall)
    	local raw = ReplicatedStorage:GetAttribute(number)

    	if type(raw) == "string" and raw ~= "" then
			print("Raw:" .. raw)
    		local parts = string.split(raw, "|")
    		local sellerUserId = tonumber(parts[1])
    		local encoded = parts[2]

    		if sellerUserId and encoded then
    			local listings = DecodeStallListings(encoded)
				print(HttpService:JSONEncode(listings))
				offers = {}

                for i, offer in listings do
		    		table.insert(
                        offers, {
    					    offer .. i = offer
    				    }
                    )
                end

				table.insert(
					Users, {
						sellerUserId = offers
					}
				)
			end
    	end
    end
end

local function buy(user, offer)
	local tp = ReplicatedStorage["shared/network@GlobalFunctions"].TradeGoToStall
	tp:FireServer(
    	0,
    	{
        	stall = 11,
        	revision = 292,
        	s = 1,
        	slot = 3,
        	price = 3,
        	n = 77,
        	quantity = 4,
        	sellerUserId = 1809947574
    	}
	)


	local buy = game:GetService("ReplicatedStorage")["shared/network@GlobalFunctions"].TradeBuy
	buy:FireServer(
    	0,
    	1809947574,
    	3,
    	1,
    	77,
    	3,
    	1,
    	292
	)
end




localSearch()