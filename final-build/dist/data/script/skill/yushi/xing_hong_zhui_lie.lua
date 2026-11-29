function GetSkillLevelData(levelname, data, level)

if (levelname == "steallifeenhance_p") then
return Getsteallifeenhance_p(level)
end;

if (levelname == "skill_cost_v") then
return Getskill_cost_v(level)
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

function Getsteallifeenhance_p(level)
result = 1+level*7
return Param2String(result,180,0)
end;

function Getskill_cost_v(level)
result = 65+level*2
return Param2String(result,0,0)
end;

function Getattackspeed_v(level)
result = level*10
return Param2String(result,180,0)
end;