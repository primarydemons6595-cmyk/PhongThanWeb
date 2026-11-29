function GetSkillLevelData(levelname, data, level)

if (levelname == "attackratingenhance_p") then
return Getattackratingenhance_p(level)
end;

if (levelname == "adddefense_v") then
return Getadddefense_v(level)
end;

if (levelname == "skill_cost_v") then
return Getskill_cost_v(level)
end;

str1 = ""
return str1
end;

function Param2String(Param1, Param2, Param3)
return Param1..","..Param2..","..Param3
end;

function Getattackratingenhance_p(level)
result1 = -(10+level*4)
result2 = 108
return Param2String(result1,result2,0)
end;

function Getadddefense_v(level)
result1 = -(65+level*15)
result2 = 108
return Param2String(result1,result2,0)
end;

function Getskill_cost_v(level)
result = 20+level*4
return Param2String(result,0,0)
end;

