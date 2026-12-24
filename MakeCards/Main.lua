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


local Pomni = {
    name = "Pomni",
    stamp = 150,
    stampEx = 160,
    art = "high423h!04g33hggg33m3m3gh!07g3gm3m3m3g3ghhh3!04h3h34!083m!059l9fmhhh3hhg33m3m3m3g3!05gh2cgg44c!04g33hggg33mm3mh!09g3g3m33m3g3h3hhh3h34!0a3m9l9l9l999f23hh3g3g3m33m3g3!06gh2lcgc3h!04g333ggg33m3m3h!08g3gm3m3m3m3g3hh3h!0d3h99299l99l99f2hhhg33m3m33m3!07gh2ccghhh!04g3h3ggg33m3mm3!09g3g3m3m!043g!0534!0a3ha99k9l99k9k998bh3g3m33m3m3gg3ggg3ghiegggih!04g33hgg33323bhh!07g3gg3m33mbm!0434!0e3l99l999l99l9lk9a2!043bm3m33gg3!05gh2111hhh!04g33h3gg33m3mm3h!08gm3m!04a2!0i3c9299l9l9k9l99l99823mb3m3b3m3g3ggg3gh31g1h3h!04g33hggg33bm3mmhmlm2!04a9a92a29m334!0e3h999l9k99l9l9kl9kll9bb3mb3m3gg3m3!04gh211ghih!04g333ggg32a2a29a929a929929a9992a!0h329l99l9l9k9k9l9k9k9l9bmb3m33g3g3ggg3ghhg1ghhhggg33h3hma2al99a929a92k92l9a92a992!0g3h999l999l9l9l9k9lklk9l2bm33mggg3m3!04ghm11cc4m!04g333434l292l29l92l9a9a9292992la!0f3h9a9l99l9k9k9kl9kk9klk99a3m33ggg33ggg3gih11ghhhggg3334443432a9a92a9a92l929l9a9992h44!065444h3329l99l9l9l9lk9lk9lklklkk9b3m3gg3gm3gg3gh211gh23!04g3h434434332la9l2929a9a9a9l2d4!0e54i9l99299k9l9k9l9klkklmgllkam3!04g33ggg3ghh11ghihggg3344434343432929al9ak29l26!0l5229k9l9l9kl9klk9klm!04glk2!05g3m3gg3ghic1ghhh!04g343434343433mal92929a26!0b5454!0b529l99k9l9kl9klkm!07g9!05g333gg3gh2c1ch4mggg34434343434344m29al9l2!085i5iiciciii5i54!06562k9l9klkkklkl!09gaggg3gm3gg3gh4j1gc4h!04g434334334343343l292!0654iicc!061cddd655i5i!0552k9l9k9l9kk!0agm!04g333g33gh6c1gi3hggg3433433343343433hl24!0454iic111c!0612ff0fffd5i555452lk9lkkkll!0bg2gg3m3mgg3ghhc1ih2hggg34!043433434333433!0454iii!051c!0710ffd222fd6c45552klk9lkk!0gg3b3g33gh41ci43hggg4!07343434333h!045i5i5c!051mc111g2c1112!06fc1i555c9klkkl!0dgmg3i33gg3gh31hi24ggg34!0934334334554i55fc!061m2cmc11jff0fffdff0fj1i555lkk9k!0ag3!04gm4bm3g3hghcci4h4ggg34!06343433433455545dff!0712d2111dff2!0812f11c456lklk!0fgmhhbhgg3ghcgiidhhgg34!0934333h555i5fff2!071md112df2!0c1d11i542kkl!0cg3gg3mi33g33ghbh4i24mg334!08343433555452ce1c!0712f2dffc!0h1i5ile!0hghbm3g33gh424hd3hgg4333g!0834355i422fff2!061cdfffde!0j145cm!0hgmib3gg3ghh4b424gg333g333g!043433454c2ffdcc!051cbffdff2!0k1i45ggg!081!04g3ggg3bhg33ggm3hd4mhg34g1ggg!073455icfdc1c!0812fffd!091em!0b144!05g!081!06gm33g33g3gggh34hg3311e1gg!04343h54c2d1iic!0912df2!091mll!0a144i!04gm3mmge1e11!05gb3g3hgmbg3!04hg3gee1e1gg!05345i1d14ic!0b12fc!091l7lc!091c4imhg3m3mmgmmge11!04gm3g33g3bg3h323gh1e1ee111g!04344ic144c!081elm1cfe!0a1le11cm2dmc11145hggm3m3mg3bgmg1e!04g3g33gmb3gh4hgg31!05e1m1!04354i1i4ic!071lmkll12c!091cmcfdffdfd!04144mh33mm3mm3m3i3gg11ggm3g3g3bg3h3i3ggeem1e1e11g3335ic14c!091lj22lecl!061m3cfffdfdfdfd!041i4hhgm3mm3m33323gggm1ggg33gbm33i3ihgg1e1ee1e111g335i11i!0a1lleceec2c2mg33ll2dfdffbfdfb!041h4hhg3bm3mg3m4h!04g32gg45mg3b3h323hgg!04e1e1e111334i1g!0e122fcf1ffcgme2fdffbfdfbdc!041cih33mmbm3m33323ggg3444555gmbg3i4hgggee1ee1e1e11gg4c1c!0a1gl32dffcf22dfd2dfdfbfdfdfd212111l4ihgb3m3mg3323hg3g3455545h3bg3h3hhg1eee1e1e11e111ic!071c2cg3mledfdfedf1dbfdfdfdfdfdbdb1cb!0414h3gmbmmm3m43i3gg3h44i5i4cbm33h4hggge1eee1e1e1gggc111gc2bdddfmggldfdfdedf212dfbfbfdfbfdd11gd!0414233m3mbmg32dh3ggg3i44i4ig3bg3h23hggeee1ee11ggg1ghg112!04dfbfdfdfdffb2cffd21mfdfdfbddd21133b!04134hgcmmmgm3h423g3g34cih4hgmb3h3i3hg1!04e1e!06g34111cdbdbfddfdfdfbfd1ffdffdc1c2b2d2m11g3mbd!041mi2g!04cmg2323!04g3bc3gg3g3m3hh4hgggee1ee1!05g3h3c111h!04dfbfdbfdfdlcfffbfff2m!051cm3m3mdb!041chhccgmmmg34h33g3g4hc3gg3gb3m3h3hggg!04e1!04gmb3mg!051hdb2dddbfd2dmjfddfdfd!04fdfdfbg3g3d2d!051hhghgmmcmh23b!04g342hgg3gmb3hh4hggge1ee!05g3bm3gg11h11mdbdb2dd2dl1dffbffbfdbfdfdfdbm3bdbd2!0513cgihmgmg3dc3m3g332i3!04g3bg3h3hhg1e1l1!04g33b3m31113h11ch2dd2b21cfd2fdfdfdffdfbfbfdff2d2bh!0513h4dhhmgmhbhb!04g3423!04gmb3hh4mhggeg13m!04gmmb3bg11ggg!091df2fdfbf2ffbf2dfd2fd2ddbd2h!051ghh43ggmgmih33gg3h423!04g3m33hhh!04ghfl2gg2ffd2bgg11ghh3!04g13dd2dfbfdfdfbd2dfdbfdbfbdb2d3c!051gg3mhg1ggh33b!04g3bmh!04gb3m3h4hgghb2ccgc2ff2322b111ggh!063bbfdbfd2f2fd2ffdbf2fbfd2ddb23!061gg33ggg1gm4hbgg3g342m!04gmb3hhh3hb2dmhc111d2h2ff2g11gh3433b!043bf2dfdbfbfdf2df2ddf2bdb242g!071!08gm34b!04g3423!04g3m33h2dffd22d2111mcg22fam11344333bb!043fbf2f2d2d2db2dbfb2db2d3bhm!061!06g1ggh3hbgg3g323m!04gb3mhbdfdbm4fffl1gc111mmi2c334334333b3b3md2b!052b2d2d2d2bd2b423gg!071!06g1gm43b!04g3423!04g3b2dffb24!04f22gcm111h2fb2c!073bbbh33m2cc2h!042b2bd2bd3d3bhm!091!08gm3hbgg3g34b2!04g2bffdbib!04f2lm2ccc1cmff2f23h334333gbg3gb22bhbhh2h2i23bi23232g!091!06gmegh3ib!04g3243!04gffdbi2d!05f2lc!042cc222mfbg!073gbggg222!063hmhmihbhb3m!091!06g3abc73h333ggg34bh!04gdb2hd!06f2d222mmm1113ccmc!043433ggmgg33dd!083h23hh2hc!081g3!06g3bmj7h323mggg3423!04g24bdff0fff2dffflc2d2g1cmcc3g!063gmgg!043bdh!053hal2hhg1g!071g333!05g3bmc7hh3bggg3h33!05g2bff0!04f2dfff21ghhmd2hmc2!063gggmg!063fd!0539922h2h2g11c1ccgg33ggh24b33dccmi3h3ggg3mb3!04gd!07fddfff2m!05gbdff2df!053!04g!043433bdd4h399l9844di4dd5d464433ggmbbm33gkkhh3b!04g33m3!05g2f0f02d2fff2g11ggghh23dm2m2h3!04g1g!073gg3b59929k9fi5i5id25d5d433ggmmbbm3meemhhm!04gh3bgggmbggcff2db00flc11gg1g3g3hccgghmc3gggmgg!053gg333bf9k99l855!04idd2d4d4334bbmb33gmmhm4m3ggg3m3b3bfa1g1c2bfff8mcggg1!04g2hg1ggg3hgggmccmg333h3g!053b29l9l921ic2gc2bibhb3bhh33bm333h4bi3mgggh3bbibm21!05g1d2mggg1!06g3m23ggh3!04gcgcm!043gg!053had9k9k9akklmfgg2bh33i333b!073mh3ihhhghb2bmmb2!07g1mcggg1g1ggg3m3hggg3g3ggg1ggg33g3gg!063mdlkllkakkkmai55ddbh34bh!063h!073h3dbafahm3g1!04g1g1!04g1!05gmb3!0gg3ggg!053gm2amgggaklkl5455455d!0434334!053h33233mb2a2abmmgg3!0ag1g1ggg3m3!0bg1ggg3ggg!053ggmk2g3gg39kli554!055bh33bh33bh3bh3bh333daaba2amh!04g1g1!07g1!04gm4h3!05g1g1!0bg333gggc2e3gggmakk445655645ib34!043h33h33h!043b2aa2aam3mg1!06g1ggg1!05ghh2h!0cg3!05g333g3gckcggg3gml9mi5i5455544h333b43b34334333hb2mamammah"
}

local EvilPomni = {
    name = "Evil Pomni",
    stamp = 150,
    stampEx = 160,
    art = "cnjcjn!06jYcYc!1gYRccc!06njcjjjcjcjcYcYcYc!05Yc!06YcYR6!0SYS!05R!05cjcn!04jcjjjYYYj!08Yc!05Y6!0TY!04SRS!05RcccnnnjcjnjcYcjcjYcYYc!08YR!0gYR!0BYSSRRSRSRRS!04RcRcccnjnjnjnjnYcYYYc!05YR!0aYRYRYY6!08YRYYR!0hYc!0aY!04SRR!04SRR!04S!04RcccnnnjjcjcYjjcYR!07Y6YYYR!0IYcYYSRSRSRSRS!04R!04SRSSS!04RcccnjcjnjjcYcYcYYYcYYc!09YRYYR!0rYc!08YSSSRSR!04S!04R!0cSRRR!05cjnY!04jcYYc!04Yc!0bYc!05Yc!09Y6!06Yc!0bYSSSR!09SR!0hSRRccncnjnjjcYYc!0cYc!0fYc!0eYc!06Y!04SR!05SRRvTRR!06mRm!0aSRRRccncnjnjjcjcYcYYR!07Yc!09Yc!05YR!0hYc!04SRRRSRRT555pTRhhmhmhgmgmRR!0aSRRcccnjc!04jcYYcYcYYR6!07Y6!06YcYYYRYRYYc!08YcYYRSRRSSRRTv!065TRhghmgmhmhmmmRmRR!09SRR!04cnjjnYjjYcYYYR!0aYcYYYcYYRYYR!0dYRSRSRSRTp!085pRh3hmhmhmhmhmg!04mRmR!07SRR!04cjnjcjYcjjYcYRYR66RY666T66v!08r6TRYR!05Y!05SRvP!0a5pThh3m3mhm3mhmhmh!07m!09SRcccnnnjccYR!046!08r5r!0a5rrTR2YYcYSSSRRv!0e5Thh3ghmhmhm3m3m3hmhhmh!04mSm!06SRRR6T!06rpr!0k5NRccRRYYYSSRRv!0g5vRh3m3m3m3g3g3m3mmhmhmhmhmhmm!04Sprrr5r!085r!0h5vOgggwcRcYSSRv!0i5vRh3mhghmhmhmhmh3m3mhmhmhmh!04mRp!0u5vO!05gwcCYSRTp!0j5pRh33m3g3h3g3gmhmhmhmhmhmmhmhmhT!065r!0n5RgggwgwwgccRT!0n5Rh3h3g3m3mh3hm3mhmhmhmhmhmhmhSp!0s5RgggwgwgwgwcRv!0n5pRh33h3h3hm3m3h3m3mhmhmhmhmhmhv!0r5TggwgwgwgwgwcT!0p5NShhm3m33h3hm3h3h3m3m3m3m3ghgT!0q5TOgwgwwwgwgwgwp!0q5Nhh33h3m3m333m3m3hm3ghghm3mhS!0q5Ogwgwwg!04wgww!0s5vh333h333h3h333m33m3mhghghgR!0p5Tgg!06wgwwwgw!0t5vhh333h!043h333h3hm3g3m3m3Ov!0n5Nc!0awgwww!0u5vhh333h33h33h33m3h3gh3h33hT!0n5Og!0ew!0v5Th!0g3m3m3m3gT!0m5T!0gw!0w5ThS!0a3h!053mhmhgS!0m5Owg!0ew!0x5Sh!073S3mSmmmCmCCC2C22!06r6!0d5i!0hw!0y5Sh33h33mmmS222!0aH9H9CC222rr!095Tcwg!0fw!0y5NR333mm22I!0fH9HH!049LC2r6!055NOg!0hw!0z5NRSm22!0jH9H9H!059LC26555Tng!0hw55NTNN!0t5rd22!0jH9HH9H9H!069LC26vc!0jwNicggiN!0r5r22!0gH!0k9LCcwg!0iwOw!04giN!0p5r2!0dH99L!0ck!0d9X!0jw!06gwONN!0l5r2!0bH999!04kK!0aeKK!04k!079LLX!0iwgwgwgggwON!0k5r2!09H99L!05kLL!0cz!04e!04k!079l!0iwgwgwwggwON!0i522!08H99kkkLIsssDAzz11zzz11!05zACCK!04k!059LL!0gwggwgwgwggwiN!0f5r2C!07H99kkLIs!05fB!051!04zB!07zCsD9!04k!049Ll!0gwgwgwwgwgwwiN!0e522!07H9kk9tJ!04fJJ2!061!04zB1!07zCffsI!04k999LL!0dwngwgwgwwgwgwwT!0d5rC!06H9LkCsJfffJ!04fx!061!04zC1!06z11DffssI!04k9kLl!0cwi!0awggnN!0b5rCH9!04H9kLsDfJfJffJfJ2!091zzC11!07zB!05fsLkkk99kX!0awOi!0bwgwON!095rCH9H9H9LKIsfff2DJ!05fB!091zz2A111!06zD!05fsIekk9kLW!09wii!0cwgwi!0856299H9H9keeffJ!04f22fJfD!0b1z2B!041!05z2fffDCC2Ikkk9kLW!07wOii!0dwgcN!075rC999H9kez2fJffJfffDBCDC!0c12B!051!04zB2ByCDfff2zKkkkL!06wniii!0fwON!05562!059kez1!05fCy11eAy1zz!0b1DC!0dzxCDfffBz!04kW!05wOiii!0dwgwnT!055rC!049kezz2fJfC1z1e!04WA1!04z!071AD2C2CBx!0bzyDfDzekkkL!05w!04i!0ewgwON55562!049kezz1fffBz1Aee!04WA!041!04z!041BDDDC!0gzCfBzekkkWwwwn!04i!0fwgwON55rC!049Kzz1BffBz1eAeeWWeA!081zzz1zBDDfD!0fz1zCDzzekkWwwwOiiOi!0gwggiN52C999kezzz2fBzzeAeeeWeeA!0c1zCfffB!0gz1zCCzzKkkwwwiiOii!07wggOg!04OgwgwiN2999kezzzxf2z1zeAeeWeeA!041z1z1!06z2DfBzzAzAzAzA!09z1z2zzekkWwciOOiiwww!09OiRRROgggRC999kezzzCf11zzeeeWWeeA!0ezDf2zzeAAeAeeA!0az1xBzzKkWwi!0cOiRRSRRR!04SgwwC99ke!04z2Cz1zzeAeWWeeA!0dzxDDBzzeeAeAeeAA!09z1zCzzekKcRnwww!05O!04RSRSRR!05SRgwL99ke!04zDyz1zzzeeeWeeeAAA1!09zBfBzzAeA!06eA!0bzCzzzkKCi!05wO!05RSS!04RSR!05Scwl9ke!05z2z1zzzeAeeW!05eWeAA!07z1D1zzeeeAeWWWeA!0az111zzKKCRSSgwwRRRSRSR!0dSnL9ke!04z1Cz1!04z!0aeWeA!08zCzzAeA!04eWeeA!0az1zCzzeKB!05ScRSSRRSSRSSRR!05SRSSSL9K!05zxB!07zA!04eAeAeAA!09z1zzA!05eAeeeA!0czCzzeKX!06SRRS!04RSRSSR!09SCLe!05z111!07zAAAeeAAA!0ezAAeAeeAAeA!0dzCzzeeW!04SRSRRSR!04SR!04SR!07SCLe!05z11!09zAeAeA!0gz!04AeeeAA!0ezB1zzKW!07SRSRSRSSRS!05R!06SCK!09zBB!07zAA!0jzAeAeeA!0gzC1zzeW!06SRRS!06RSSSRRR!06S2W!09zDffD2CBA11!0Cz11xzC1zzee!06S!08R!04S!05R!05Sy!07z1z2!08fDD2xwwXWwwwxB2221CB22AAeAxAA!051BCCC2DD2xzC1zzeW!06SRRSSS!04R!05SRSR!05S1!07zxzC!0af2wgg!04mCCBffD12CfDCK2CXmmggwnD2!05fDfBz21zzeW!06SRRRSSRRSRSSSRSRRSSSRSR1!07zBzx!0af2wgmUma99LCff2x2BffDKH9aUmmggnfD!04fDDD1z2zzzAW!06SRRSSS!04RSR!04SRSRRRSc1!07z2zzD!09fDX2aamma9LCfDBBD1fffKHa2ma2mmCfffDfDfD2z12!04zX!06SRRR!04SRRSRSSRSSSRSRSc!08z21zC!0afBC92ggmCWDfD12f12ffCC2ggU9aWD!04f!04DBzCBzzz1CR!06SR!06SRRSSRSSSRSSRSn!08z2Cz1D!09f2WamgggWCfDC1DfBCffDBmg3maLCfffDfDDD2zzD1zzz1!05SRS!05RSRSRSRRRSRSRRSSSx!08z221zC!0af2BwwgwCff21CffC1fff2wggXWCffDf!04D2BzB2!04zx!07S!08R!09SRRRS1!08z2DCzz2!0afD2C2DufDB1DffDzCfffDCcC2!04f!05D2zz2B!04zx!07S!05RSRSSRRRSRRR!04SR!09zCDDxz12D!0dfDDBzC!04fC1D!08f!07D21zC2!05zx!07SRRRSRRSSS!05RSR!04Sc!09zC2DD1z1CDfDfDfDfDfDDfDBzB!05fDzBD!04fDfDf!05D2xzxDC!05z1!07SRRSSRSRSRR!04S!04RSSn!09zC2DCCxzzBC!05Df!04DC1zB!07fCzBDfDf!07D221z1D2B!06zRSRSRRSRSRRSSRSRRRSS!06RSx!09zB2DDfDB1z11xB!04CBB1z1BD!08fCzx2!08D2C1z1DD2B!06zRSS!0bRSRSSRSSRRSRRS1!09zB2DDfffDCx1!08z1BD!0afDBzzB22DD22B1zzxDD22x!06zc!06S!07RSS!04RSRRSRSR1!09zBC2D!06fD!07C2!0ffC1zzz111zzz1CfD222x!06zn!04SRSS!04RSRRS!04RSRRSRSR!0azBC2DDfD!04f2D!0mfD2B11z1xB2!04D22C1!06zx!04S!06RSRRSRSRRSRSRSRRc!0azxCCDDffD!0vfDDfff!04D222C!07z1!06SRRRSSRS!05RSRRRSRcn!0az1CC2DDDfD!0pfDfDfDf!07D222Cx!07z1RR!04SRSRRSSSRSRRSRRSRROvn!0az1BBC!04DfDfD!0kfDffDfDfDf!05D!042B!09zRSSSRSRSRSRRRSSRSRRSSRRv5x!0az1nBC22!05DfDD!0gfDffDfDf!09D222c1!09zcSR!04S!04RS!04RSSSRgRp5r1!0az1nxnC22!06D22D!0bfDfDfDfDf!09D!042c1!0azcSRSRRSSRRRS!04RSRRgR555T1!0bzcnxBC22!05DfD22DDDfDfDfDfffDfDfDDf!07D!042cnn11!08znS!04RSRSRRRSRSSSRgOv555T!0czccn1nC22!06Df22C22DDfffDfDfDf!0aD222S!04cn!09z1TRSSS!06RSSRSRghv!045c!0czcicn1nC!042!05DfffDD222!0fD!042Scc!04O1!09zcSRRS!07RSRSmhR!055n!0czniicn1c!062!08DfDf!0dD!052SccOiiiO1!09znTS!0aRShgON!055x!0czxiiOcnnB1C!052!0kD!052SRccO!04ic!0aznRSS!08RSRggR!0651!0cz1iiiOnn1zzAX!072D2!09D!092Cnnc!06ic!0azxcSRS!05RSRSgggN!055v1!0cz1!04iOn1zzezeel!0l2Scx11n!07in!0az1wRRSSRRSSSRRggh!075!0ez!04iOcxz!08eKlC!0b2CCCBxz11xxniiNNiii1!0azxn!08RSSgggT!075n1!0czO!04iOneeK!07kKKee1B!05WAAA!05z1xwwniiNi5iT1!09zxwwRSS!05RSSgggN!085T1!0bzc!04iOBeK!0bke1cW!04K!06ez1x!04wONNi5ii!08z1xwwwRSS!04RSRSgggN!095Rx!0azn!04iOBK!0ckexRRK!05kKKKeA1!06wiNiNiO!06z1nn!04wSSS!04RSRRggO!0a5igwx1!07z1!04iOne!04k!079kAwiTCk9!05kKecnxwwwgwONiiin!05znOic!04wSSS!05RSRggO!095NRggwwx1!05z1!05icxAkkk9k!059kWwiNTK9!05kKBOOn!04wgwiNii1zzz1O!04inwwwSSS!04RSRSggON!095h!04gwwx1!04zciiiOnwwAWLL99L999LWgiN6Bk9kkkKCiiin!04wgwniii1z1n!06iOwwcSRS!05RSRggO!095NO!04g!04w11zzciiiOn!04wWlL!059LwgONN6BLkkkC!04iO!05wgwOiizn!08iOwwBCS!04RSRRSggON!095O!06gwwwx11OiiiOwwwggwwXL!049LwgO5N5TLkkC!06in!07wiiR!0aiwWKCSSS!06RcggN!085NOggwgg!06wOiiiOnwgwgwgggwXL99lwgONN5TCKC!07iO!07wn!0cixkkk2!07RSRgwN5N5N5N5N5Ogggwg!06w!04iOnww!08gwXCXggON5N5iR6!08i!08wn!0aiRWkkkCSRSSRRSRRggi5N5N5N5NNOwwwg!06wn!04iOw!0cgwmggON5i5i6!09in!08wO!09iCk9kkC!04RS!04RcwONNN5i5i5NOgg!08wniiiOwwgw!0fgN55N5i5!08iO!09wc!06iOCL9kkXS!05R!05SgwTNi5i5i54O!0awOiiOOw!0igN5i5i5i5!07iOn!09wn!04icBL9kkKCSS!0aRwONiiNi5iNO!0awiiOOwww!0hgT55i5!0aiOc!0bwncBL99kkKCSSRc!06RcRRgnTi4i4i4iO!09wOiiOnwgw!0hgTN56i5i5!08iRRcn!05wxxAAkk99kkkCSRRSRRRc!07RwO!06i4i!09wOiOOwww!0hgwT6T6T6!0aiRSSS!04RcAA!07kKCD2SSS!09RcRRn!08i!08wOiOc!04w!0ggXX!05LCT6!08iRRSSRRSR2Ae!05kKkIDDDSS!0cRSRn!07i!08wOOO!05w!0egmXL!059kkKC!08i!05RSSRSXAe!04KCC2DfDSSSRS!07RSRRRScc!05i!07wccnx!05w!0egX!099kKC!07i!0aRS!05C2DsfDDRSS!0dRCLL!05CB!05AWKeA1!05w!0dgXL99H!069kkKT!05iO!07RS!06RS2DfffDSRRRcRRc!09RCL!049L9L9L9!04kKeA!05w!0dgl999HH!059kkKR!05iORRRS!08RSR2!04fDDSS!04Rcc!07RSRCL!0a9!04kKe1!04wgw!0bgXL!059H!049kkkB!05i!08RSRRSRS2!04fDDSRS!08Rc!06RCL9k!059!06kKeA1!05w!0cgXL!0a9kkkB!05i!0dR2DfffDDSRRRSS!0dRSCK!0akKeeA1!05wgw!0bgXL!099!04kB!04iO!07RSRSScSD!04fD2RSRRSRc!0dRSCXBWKkKkKKWBBCc!07w!0cgXL!079!05kKB!04iO!08RSRSSDfffDD2!0bRcRcRRRSRcc!04RS2DDD2CCRSRR!06wgw!0bgwL!069k9!04keR!04i!04R!06CSCD!04fD2!04RSRRRc!0eRcRRR2ffDD2S!04R!07w!0cgwlkk9!08kKARiiiORRcW!05KkK2fffDD2S!07RScRRc!0dRcR2fffD2SSRRRc!05wgw!0bgww!0akKec!04iORRAK!06k9sssIHLCSRc!07Rc!0dRSRRR2fffD2S!05R!06wgw!0agwwWK!06kKeec!04iOORBeK!06k!04L!04kX!07RcRcRRc!07Rc!04RSR2fffD2!05RS!06wggw!09gwwwAWKKKeeexcc!04iOOcBeKkkk!079k9kkKS!09Rc!07RS!08RDfffD2!05RSc!06wggw!08g!05wxAABB!05cRiOOOcxeKkkk!079!04kK!09Rc!09RcRRS!04RDfffD2!07R!07wggw!05gwgg!06wnROcBeeKKBROOn1ze!04k999k9!05kW!05RS!04Rcc!0fRDfffD2!04RSRR!08wggwgwgggwg!06wxcBK!06kKcOnx1ee!0ckKBS!0aRc!0fRDfffD2!07Rc!05wgwwgwggwggg!07wxW!09kKcc111Aee!04kLL9LHIDxxcRc!09RcRc!0bRDfffD2RRRc!04R!07wgwgwggwggg!06wek!069k9kkBcn11xz11AzADDDtDDDX11cS!04R!06cRccRRccRR!04cDfffD2RRRc!04Rc!0awgwgwwg!05wWk!079k9kkeccn1x1xx11m!07DCxxxccRRR!04cRccRR!05cRccRcDffDD2cR!06cR!0bwgwgwg!05wWL!089kkkKCcn1xx1wxw!09Dxx1n2SRR!06cR!09cRRRDfffD2cccR!06c!0bwgwg!06wL!089k9kkKBOn1xwxwwS!09DCxxBDDDS!05cRccR!0ac!04fD2cRRccRRccc!0cwgwgwgwwwkk!079!04kKccn11cxww!0bDCn2!04D!0acRccR!05cfffDD2ccRccRRRcRc!0awgwgwg!04wKk!059k9!04kecOn1xnxww!0iDcccRR!06cRccRcRRcfffDD2cRcRc!06R!0bwgwgwgwgwWkk999k9!04kKeROn!04xwwC!0hD!04cR!08cRR!04cfffDD2!06Rc!05R!0awgwgwgwgww!0akKeciOc1xxnxm!0iD!0dcR!04cRfffDDC!05Rccc!04Rc!0awgwgggwgwW!08kKeBiiOcn1xxBB!0iD!0ccRcccRcRfffDD2RRRcc!08Rc!07wgwggwgggwwwA!05kKeexOiiicn11wwwX2!0gD!0gcRRRfffDDC!0aRcRRR!08wgw!06gwwwAAeeeAA1c!04iOn1zwww2!0hD!0fcRRRCfffDDCCCcCRcRRc!05Rc!06wgw!08g!04w!05xwn!04iOnxzWnwC2!0bD22DDD!09cRRccc!05CfffDDLLkkKXc!07RcR!07wgw!09g!08wn!04iOcxzAxwwX!0bDmCCD2!06cR!05cRCCLLkLsDDDIL!04kKBRc!05RcRc!05wgw!0ag!08wn!05icxeAxww2!0aD2wwcD2"
}

printLoop("Fire", Pomni, EvilPomni)
