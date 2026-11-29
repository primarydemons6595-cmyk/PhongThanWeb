--description: ÍÁ
--author: yichuan
--date: 2005/3/10

function InitMission()
  StartMissionTimer(4,9,18*15*60);--15·ÖÖÓºó¹Ø±Õ
  SetGlobalValue(4,1);--ÔÊÐí±¨ÃûÁË
  SetMissionV(1, random(100000))
	local d= GetGlobalValue(415)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(415,0)
	end;

	local d= GetGlobalValue(416)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(416,0)
	end;

	local d= GetGlobalValue(417)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(417,0)
	end;

	local d= GetGlobalValue(418)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(418,0)
	end;

	local d= GetGlobalValue(419)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(419,0)
	end;  
  RevivalAllNpc();  
  AddGlobalCountNews("<color=green>Cöa V¹n Tiªn trËn (Phong)<color> ®· më, mäi ng­êi cã thÓ ®Õn <color=green>Phong ThÇn ®µi<color> dïng Phong Linh phï ®Ó vµo.", 1);
end;

function RunMission()
    SetGlobalValue(4,2);--ÐÞ¸ÄÕ½¶·×´Ì¬
	idx = 0;
	for i = 1 , 500 do 
	 idx, pidx = GetNextPlayer(4,idx, 0);
	 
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
	local d= GetGlobalValue(430)--Çå³ý´«ËÍÃÅ
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(430,0)
	end;
  SetGlobalValue(4,0);--²»ÔÊÐí±¨ÃûÁË
  StopMissionTimer(4,5);
  GameOver();
  AddLocalCountNews("<color=green>Cöa V¹n Tiªn trËn (Phong)<color> ®· ®ãng.", 1);
end;

function GameOver()
  idx = 0;
  for i = 1 , 100 do 
	  idx, pidx = GetNextPlayer(4,0,0);
	  if (idx == 0) then 
 	  	break;
 	  end;
	  	PlayerIndex = pidx;
		LockCamp(0)--½â³ýÕóÓªËø¶¨
		SetFightState(0)
		SetLogoutRV(0)
	  	NewWorld(1,1510,3289); -- ÍË³öµØÍ¼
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
