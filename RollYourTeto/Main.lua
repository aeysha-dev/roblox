-- Roll your teto



-- Claim Achievements
local Event = game:GetService("ReplicatedStorage").Remotos.Logros
Event:InvokeServer(
    "ReclamarTodos"
)

-- Upgrade 
local Event = game:GetService("ReplicatedStorage").Remotos.AccionMejoras
Event:InvokeServer(
    "Comidas2"
)

-- Roll Skin
local Event = game:GetService("ReplicatedStorage").Remotos.Skins
Event:InvokeServer(
    "Abrir",
    nil
)

-- Equip best
local Event = game:GetService("ReplicatedStorage").Remotos.AccionTetos
Event:InvokeServer(
    "EquiparMejores",
    nil
)

-- tp
local Event = game:GetService("ReplicatedStorage").Remotos.AccionTienda
Event:InvokeServer(
    "Teletransportar",
    1
)

-- Buy Zone
local Event = game:GetService("ReplicatedStorage").Remotos.ComprarZona
Event:InvokeServer(
    2
)

-- Use Potion
local Event = game:GetService("ReplicatedStorage").Remotos.AccionTienda
Event:InvokeServer(
    "UsarPocion",
    "Rapidez"
)

-- Rebirth
local Event = game:GetService("ReplicatedStorage").Remotos.Renacer
Event:InvokeServer()

-- Tower
local Event = game:GetService("ReplicatedStorage").Remotos.Torre
Event:InvokeServer(
    "Rapida",
    nil
)

-- Park

local Event = game:GetService("ReplicatedStorage").Remotos.SalaJuegos
Event:InvokeServer(
    "Comer",
    "Teto-Arc"
)

local Event = game:GetService("ReplicatedStorage").Remotos.SalaJuegos
Event:InvokeServer(
    "Bonk",
    "Teto-Arc"
)