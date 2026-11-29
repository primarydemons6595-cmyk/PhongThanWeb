--description: 火start
--author: yichuan
--date: 2005/3/16

function OnTimer()
	idx = SubWorldID2Idx(69); -- 确保地图在这台服务器
	if (idx == -1) then 
			return
	end;

	SubWorld = idx; -- 任务开启必需的变量
  StopMissionTimer(3,8);
  StartMissionTimer(3,4,18*30*60);--半小时后关闭
  AddGlobalCountNews("<color=green>V筺 Ti猲 tr薾 (H醓)<color>  ng", 20);--提示进入万仙阵的玩家可以战斗，关闭入口
  RunMission(3);
end;
