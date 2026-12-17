local globalFunctions = game:GetService("ReplicatedStorage")["shared/network@GlobalFunctions"]
local globalEvents = game:GetService("ReplicatedStorage")["shared/network@GlobalEvents"]

local function printBlank(cardType)
    local Event = globalFunctions.PrintBlankCard
    Event:FireServer(
        0,
        cardType
    )
end

local function checkName(name)
    local Event = globalFunctions.CheckCardName
    Event:FireServer(
        0,
        name
    )
end

local function saveCard(name, stamp, art)
    local Event = globalEvents.SaveCardProgress
    Event:FireServer(
        "roll",
        name,
        stamp,
        art
    )
end

-- Must be called after saving, the card cannot be changed after the attack selection
local function rollAttack(cardType, name, art)
    local Event = globalFunctions.RollCardAttack
    Event:FireServer(
        0,
        cardType,
        nil,
        name,
        art
)
end

local function finishCard(name, stamp, art)
    local Event = globalFunctions.FinishCard

    local connection
    connection = Event.OnClientEvent:Connect(
        function(arg1, arg2, arg3)

            connection:Disconnect()

            if type(arg3) ~= "table" or not arg3.ok or type(arg3.card) ~= "table" then
		        return
	        end

            return arg3.card

        end
    )

    return Event:FireServer(
        0,
        name,
        stamp,
        art
    )
end

local function loadCard()
    local Event = globalFunctions.LoadCarriedCard
    Event:FireServer(
        0
    )
end

local function printCard(name, cardType, stamp, art)
    printBlank(cardType)
    task.wait(0.1)
    checkName(name)
    task.wait(0.1)
    saveCard(name, stamp, art)
    task.wait(0.1)
    rollAttack(cardType, name, art)
    task.wait(0.1)
    card = finishCard(name, stamp, art)
    task.wait(0.5)
    loadCard()
    
    return card
end

local function deleteCard(id)
    local Event = globalFunctions.DeleteCards
    Event:FireServer(
        0,
        {
            id
        }
    )
end

local pomni = "high423h!04g33hggg33m3m3gh!07g3gm3m3m3g3ghhh3!04h3h34!083m!059l9fmhhh3hhg33m3m3m3g3!05gh2cgg44c!04g33hggg33mm3mh!09g3g3m33m3g3h3hhh3h34!0a3m9l9l9l999f23hh3g3g3m33m3g3!06gh2lcgc3h!04g333ggg33m3m3h!08g3gm3m3m3m3g3hh3h!0d3h99299l99l99f2hhhg33m3m33m3!07gh2ccghhh!04g3h3ggg33m3mm3!09g3g3m3m!043g!0534!0a3ha99k9l99k9k998bh3g3m33m3m3gg3ggg3ghiegggih!04g33hgg33323bhh!07g3gg3m33mbm!0434!0e3l99l999l99l9lk9a2!043bm3m33gg3!05gh2111hhh!04g33h3gg33m3mm3h!08gm3m!04a2!0i3c9299l9l9k9l99l99823mb3m3b3m3g3ggg3gh31g1h3h!04g33hggg33bm3mmhmlm2!04a9a92a29m334!0e3h999l9k99l9l9kl9kll9bb3mb3m3gg3m3!04gh211ghih!04g333ggg32a2a29a929a929929a9992a!0h329l99l9l9k9k9l9k9k9l9bmb3m33g3g3ggg3ghhg1ghhhggg33h3hma2al99a929a92k92l9a92a992!0g3h999l999l9l9l9k9lklk9l2bm33mggg3m3!04ghm11cc4m!04g333434l292l29l92l9a9a9292992la!0f3h9a9l99l9k9k9kl9kk9klk99a3m33ggg33ggg3gih11ghhhggg3334443432a9a92a9a92l929l9a9992h44!065444h3329l99l9l9l9lk9lk9lklklkk9b3m3gg3gm3gg3gh211gh23!04g3h434434332la9l2929a9a9a9l2d4!0e54i9l99299k9l9k9l9klkklmgllkam3!04g33ggg3ghh11ghihggg3344434343432929al9ak29l26!0l5229k9l9l9kl9klk9klm!04glk2!05g3m3gg3ghic1ghhh!04g343434343433mal92929a26!0b5454!0b529l99k9l9kl9klkm!07g9!05g333gg3gh2c1ch4mggg34434343434344m29al9l2!085i5iiciciii5i54!06562k9l9klkkklkl!09gaggg3gm3gg3gh4j1gc4h!04g434334334343343l292!0654iicc!061cddd655i5i!0552k9l9k9l9kk!0agm!04g333g33gh6c1gi3hggg3433433343343433hl24!0454iic111c!0612ff0fffd5i555452lk9lkkkll!0bg2gg3m3mgg3ghhc1ih2hggg34!043433434333433!0454iii!051c!0710ffd222fd6c45552klk9lkk!0gg3b3g33gh41ci43hggg4!07343434333h!045i5i5c!051mc111g2c1112!06fc1i555c9klkkl!0dgmg3i33gg3gh31hi24ggg34!0934334334554i55fc!061m2cmc11jff0fffdff0fj1i555lkk9k!0ag3!04gm4bm3g3hghcci4h4ggg34!06343433433455545dff!0712d2111dff2!0812f11c456lklk!0fgmhhbhgg3ghcgiidhhgg34!0934333h555i5fff2!071md112df2!0c1d11i542kkl!0cg3gg3mi33g33ghbh4i24mg334!08343433555452ce1c!0712f2dffc!0h1i5ile!0hghbm3g33gh424hd3hgg4333g!0834355i422fff2!061cdfffde!0j145cm!0hgmib3gg3ghh4b424gg333g333g!043433454c2ffdcc!051cbffdff2!0k1i45ggg!081!04g3ggg3bhg33ggm3hd4mhg34g1ggg!073455icfdc1c!0812fffd!091em!0b144!05g!081!06gm33g33g3gggh34hg3311e1gg!04343h54c2d1iic!0912df2!091mll!0a144i!04gm3mmge1e11!05gb3g3hgmbg3!04hg3gee1e1gg!05345i1d14ic!0b12fc!091l7lc!091c4imhg3m3mmgmmge11!04gm3g33g3bg3h323gh1e1ee111g!04344ic144c!081elm1cfe!0a1le11cm2dmc11145hggm3m3mg3bgmg1e!04g3g33gmb3gh4hgg31!05e1m1!04354i1i4ic!071lmkll12c!091cmcfdffdfd!04144mh33mm3mm3m3i3gg11ggm3g3g3bg3h3i3ggeem1e1e11g3335ic14c!091lj22lecl!061m3cfffdfdfdfd!041i4hhgm3mm3m33323gggm1ggg33gbm33i3ihgg1e1ee1e111g335i11i!0a1lleceec2c2mg33ll2dfdffbfdfb!041h4hhg3bm3mg3m4h!04g32gg45mg3b3h323hgg!04e1e1e111334i1g!0e122fcf1ffcgme2fdffbfdfbdc!041cih33mmbm3m33323ggg3444555gmbg3i4hgggee1ee1e1e11gg4c1c!0a1gl32dffcf22dfd2dfdfbfdfdfd212111l4ihgb3m3mg3323hg3g3455545h3bg3h3hhg1eee1e1e11e111ic!071c2cg3mledfdfedf1dbfdfdfdfdfdbdb1cb!0414h3gmbmmm3m43i3gg3h44i5i4cbm33h4hggge1eee1e1e1gggc111gc2bdddfmggldfdfdedf212dfbfbfdfbfdd11gd!0414233m3mbmg32dh3ggg3i44i4ig3bg3h23hggeee1ee11ggg1ghg112!04dfbfdfdfdffb2cffd21mfdfdfbddd21133b!04134hgcmmmgm3h423g3g34cih4hgmb3h3i3hg1!04e1e!06g34111cdbdbfddfdfdfbfd1ffdffdc1c2b2d2m11g3mbd!041mi2g!04cmg2323!04g3bc3gg3g3m3hh4hgggee1ee1!05g3h3c111h!04dfbfdbfdfdlcfffbfff2m!051cm3m3mdb!041chhccgmmmg34h33g3g4hc3gg3gb3m3h3hggg!04e1!04gmb3mg!051hdb2dddbfd2dmjfddfdfd!04fdfdfbg3g3d2d!051hhghgmmcmh23b!04g342hgg3gmb3hh4hggge1ee!05g3bm3gg11h11mdbdb2dd2dl1dffbffbfdbfdfdfdbm3bdbd2!0513cgihmgmg3dc3m3g332i3!04g3bg3h3hhg1e1l1!04g33b3m31113h11ch2dd2b21cfd2fdfdfdffdfbfbfdff2d2bh!0513h4dhhmgmhbhb!04g3423!04gmb3hh4mhggeg13m!04gmmb3bg11ggg!091df2fdfbf2ffbf2dfd2fd2ddbd2h!051ghh43ggmgmih33gg3h423!04g3m33hhh!04ghfl2gg2ffd2bgg11ghh3!04g13dd2dfbfdfdfbd2dfdbfdbfbdb2d3c!051gg3mhg1ggh33b!04g3bmh!04gb3m3h4hgghb2ccgc2ff2322b111ggh!063bbfdbfd2f2fd2ffdbf2fbfd2ddb23!061gg33ggg1gm4hbgg3g342m!04gmb3hhh3hb2dmhc111d2h2ff2g11gh3433b!043bf2dfdbfbfdf2df2ddf2bdb242g!071!08gm34b!04g3423!04g3m33h2dffd22d2111mcg22fam11344333bb!043fbf2f2d2d2db2dbfb2db2d3bhm!061!06g1ggh3hbgg3g323m!04gb3mhbdfdbm4fffl1gc111mmi2c334334333b3b3md2b!052b2d2d2d2bd2b423gg!071!06g1gm43b!04g3423!04g3b2dffb24!04f22gcm111h2fb2c!073bbbh33m2cc2h!042b2bd2bd3d3bhm!091!08gm3hbgg3g34b2!04g2bffdbib!04f2lm2ccc1cmff2f23h334333gbg3gb22bhbhh2h2i23bi23232g!091!06gmegh3ib!04g3243!04gffdbi2d!05f2lc!042cc222mfbg!073gbggg222!063hmhmihbhb3m!091!06g3abc73h333ggg34bh!04gdb2hd!06f2d222mmm1113ccmc!043433ggmgg33dd!083h23hh2hc!081g3!06g3bmj7h323mggg3423!04g24bdff0fff2dffflc2d2g1cmcc3g!063gmgg!043bdh!053hal2hhg1g!071g333!05g3bmc7hh3bggg3h33!05g2bff0!04f2dfff21ghhmd2hmc2!063gggmg!063fd!0539922h2h2g11c1ccgg33ggh24b33dccmi3h3ggg3mb3!04gd!07fddfff2m!05gbdff2df!053!04g!043433bdd4h399l9844di4dd5d464433ggmbbm33gkkhh3b!04g33m3!05g2f0f02d2fff2g11ggghh23dm2m2h3!04g1g!073gg3b59929k9fi5i5id25d5d433ggmmbbm3meemhhm!04gh3bgggmbggcff2db00flc11gg1g3g3hccgghmc3gggmgg!053gg333bf9k99l855!04idd2d4d4334bbmb33gmmhm4m3ggg3m3b3bfa1g1c2bfff8mcggg1!04g2hg1ggg3hgggmccmg333h3g!053b29l9l921ic2gc2bibhb3bhh33bm333h4bi3mgggh3bbibm21!05g1d2mggg1!06g3m23ggh3!04gcgcm!043gg!053had9k9k9akklmfgg2bh33i333b!073mh3ihhhghb2bmmb2!07g1mcggg1g1ggg3m3hggg3g3ggg1ggg33g3gg!063mdlkllkakkkmai55ddbh34bh!063h!073h3dbafahm3g1!04g1g1!04g1!05gmb3!0gg3ggg!053gm2amgggaklkl5455455d!0434334!053h33233mb2a2abmmgg3!0ag1g1ggg3m3!0bg1ggg3ggg!053ggmk2g3gg39kli554!055bh33bh33bh3bh3bh333daaba2amh!04g1g1!07g1!04gm4h3!05g1g1!0bg333gggc2e3gggmakk445655645ib34!043h33h33h!043b2aa2aam3mg1!06g1ggg1!05ghh2h!0cg3!05g333g3gckcggg3gml9mi5i5455544h333b43b34334333hb2mamammah"
    
local print = printCard("Pomni", "Fire", 100, pomni)