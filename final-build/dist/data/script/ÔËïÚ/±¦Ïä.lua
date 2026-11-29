--description:镖车
--author:荣蒋飞
--data:2004.7.27

function main()
	local mapid2,x,y,carriageindex,palyername,lasttime,carriagenpcindex,carriagelevel
	lasttime=600
	playername=GetName()
	mapid,x,y = GetNpcWorldPos(DialogNpcIdx)
	x = 32 * x
	y = 32 * y
	--删除宝箱
	DelNpc(DialogNpcIdx)
	--原地生成一个新镖车，车主为点击这个Npc的人
	carriageindex=NewSiegeWeapon(mapid,x,y,363)
	carriagelevel=1
	carriagenpcindex = GetSiegeWeaponNpcIndex(carriageindex)
	SetNpcScript(carriagenpcindex, "\\script\\运镖\\镖车.lua" )
	SendCarriage(carriageindex,playername,carriagelevel,lasttime)
	--变阵营
	if (carriagenpcindex>0 )then
	if(GetPK()>=88) then
		      SetNpcCurCamp ( carriagenpcindex , 8 )
		      SetCamp(8)   --Rocker 修改成永久阵营2004-9-4 17:37
			SetCurCamp(8)
		else
		      SetNpcCurCamp ( carriagenpcindex , 2 )
		      SetCamp(2)   --Rocker 修改成永久阵营2004-9-4 17:37
			SetCurCamp(2)
	end;
		AddGlobalCountNews("<color=green>"..playername.."<color> 畂箃 頲 ti猽 xa!",10)
	end;
end;

