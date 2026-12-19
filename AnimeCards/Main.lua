local Request = game:GetService("ReplicatedStorage").Remotes.Request

for i = 1, 100 do

print(i)
local Start = Request:InvokeServer(
    "StartGame",
    {
        game = "ramen"
    }
)

task.wait(10)
local Token = Start.token

local Finish = Request:InvokeServer(
    "FinishGame",
    {
        game = "ramen",
        token = Token,
        score = 100
    }
)

end