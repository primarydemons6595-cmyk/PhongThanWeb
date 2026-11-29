--description: ÍÁ
--author: yichuan
--date: 2005/3/10

function InitMission()
StartMissionTimer(1,6,18*15*60);--15·ÖÖÓºó¹Ø±Õ
SetGlobalValue(1,1);--ÔÊÐí±¨ÃûÁË
SetMissionV(1, random(100000))
	local d= GetGlobalValue(400)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(400,0)
	end;

	local d= GetGlobalValue(401)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(401,0)
	end;

	local d= GetGlobalValue(402)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(402,0)
	end;

	local d= GetGlobalValue(403)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(403,0)
	end;

	local d= GetGlobalValue(404)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(404,0)
	end;  
RevivalAllNpc();  
AddGlobalCountNews("<color=green>V¹n Tiªn trËn (thæ)<color> ®· më, mäi ng­êi cã thÓ ®Õn <color=green>Sïng Thµnh §¹i Doanh<color> dïng thæ Linh phï ®Ó vµo.", 1);
end;

function RunMission()
    SetGlobalValue(1,2);--ÐÞ¸ÄÕ½¶·×´Ì¬
	idx = 0;
	for i = 1 , 500 do 
	 idx, pidx = GetNextPlayer(1,idx, 0);
	 
	 if (idx == 0) then 
	 break;
	 end;
	 
	 if (pidx > 0) then
	   PlayerIndex = pidx;
	   SetFightState(1);
	 end;
    end;
	--´ËÊ±ÎªGM·¢²¼ÃüÁî£¬ÕýÊ½´òÏìÕ½¶·
	PutMessage("TrËn chiÕn b¾t ®Çu, mäi ng­êi h·y anh dòng chiÕn ®Êu!");
	Msg2MSAll(1, "TrËn chiÕn b¾t ®Çu, mäi ng­êi h·y anh dòng chiÕn ®Êu!");
	 
end;

function EndMission()
	local d= GetGlobalValue(427)--Çå³ý´«ËÍÃÅ
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(427,0)
	end;
  SetGlobalValue(1,0);--²»ÔÊÐí±¨ÃûÁË
  StopMissionTimer(1,2);
  GameOver();
  AddLocalCountNews("<color=green>Cöa V¹n Tiªn trËn (thæ)<color> ®· ®ãng.",1);
end;

function GameOver()
  idx = 0;
  for i = 1 , 100 do 
	  idx, pidx = GetNextPlayer(1,0,0);
	  if (idx == 0) then 
 	  	break;
 	  end;
	  	PlayerIndex = pidx;
		LockCamp(0)--½â³ýÕóÓªËø¶¨
		SetFightState(0)
		SetLogoutRV(0)
	  	NewWorld(2,1650,3159); -- ÍË³öµØÍ¼
  end;
end;

function OnLeave(RoleIndex)
PlayerIndex = RoleIndex;
str2 = GetName().."Rêi khái chiÕn tr­êng";
Msg2MSAll(1, str2);
LockCamp(0)--½â³ýÕóÓªËø¶¨
SetFightState(0)
		for x=66,69 do
			if(HaveHandItem(3,x,0,0)>=1)then
				DelHandItem(3,x,0,0)
			end;
		end;
		for i=1,60 do
				if(HaveNormalItem(3,66,0,0)>=1)then
							DelNormalItem(3,66,0,0)
				elseif(HaveNormalItem(3,67,0,0)>=1)then
							DelNormalItem(3,67,0,0)	
				elseif(HaveNormalItem(3,68,0,0)>=1)then
							DelNormalItem(3,68,0,0)
				elseif(HaveNormalItem(3,69,0,0)>=1)then
							DelNormalItem(3,69,0,0)
				else
							break;
				end;
		end;
end;
