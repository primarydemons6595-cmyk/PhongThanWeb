function GetSkillLevelData(levelname, data, level)

if (levelname == "life_v") then
return Getlife_v(level)
end;

if (levelname == "attackspeed_v") then
return Getattackspeed_v(level)
end;

str1 = ""
return str1
end;

function Param2String(Param1, Param2, Param3)
return Param1..","..Param2..","..Param3
end;

function Getlife_v(level)
result = level*5+50
return Param2String(result,0,0)
end;

function Getattackspeed_v(level)
result = level*10
return Param2String(result,0,0)
end;
