--description: ÍÁ
--author: yichuan
--date: 2005/3/16

function OnTimer()
	idx = SubWorldID2Idx(67); -- È·±£µØÍ¼ÔÚÕâÌ¨·şÎñÆ÷
	if (idx == -1) then 
			return
	end;

	SubWorld = idx; -- ÈÎÎñ¿ªÆô±ØĞèµÄ±äÁ¿
  StopMissionTimer(1,6);
  StartMissionTimer(1,2,18*30*60);--°ëĞ¡Ê±ºó¹Ø±Õ
  AddGlobalCountNews("<color=green>Cöa V¹n Tiªn trËn (thæ)<color> ®· ®ãng", 20);--ÌáÊ¾½øÈëÍòÏÉÕóµÄÍæ¼Ò¿ÉÒÔÕ½¶·£¬¹Ø±ÕÈë¿Ú
  RunMission(1);
end;
