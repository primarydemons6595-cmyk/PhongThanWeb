--福泽天佑.lua
--author:qiufan
--date:2009/10/20


function main(skillLevel,mapX,mapY)--技能等级、需要投放的地点的像素坐标

	if(PlayerIndex == nil or PlayerIndex <= 0) then--没有玩家信息
		return
	end
	local m,x,y = GetWorldPos()
        --计算投放点的距离。控制距离在一定范围内（技能表中也能控制该距离，这里可能不需要）

         --添加图腾
	local NpcIdx = AddTotemNpc(1478,skillLevel,SubWorld,mapX,mapY)--这里随便加了一个NPC，编号根据实际而定，npc的等级

	if NpcIdx ~= nil and NpcIdx > 0 then

	    SetAIScript( NpcIdx,"\\script\\ai\\火图腾.lua" )
		SetNpcName(  NpcIdx, "<color=yellow>V藅 t?Ph莕 H醓<color>" )
	end
end
