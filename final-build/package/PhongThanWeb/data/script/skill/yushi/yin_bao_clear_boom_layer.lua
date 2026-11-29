function GetSkillLevelData(levelname, data, level)

    if (levelname == "magic_clear_boom_layer_b") then
        return On_magic_clear_boom_layer_b(level)
    end;

    return ""
end;

function Param2String(Param1, Param2, Param3)
    return Param1..","..Param2..","..Param3
end;

function On_magic_clear_boom_layer_b(level)
    return Param2String(level, 0, 0)
end;
