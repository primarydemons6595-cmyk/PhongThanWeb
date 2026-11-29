--description: Ë®
--author: yichuan
--date: 2005/3/10

function InitMission()
  StartMissionTimer(2,7,18*15*60);--15·ÖÖÓºó¹Ø±Õ
  SetGlobalValue(2,1);--ÔÊÐí±¨ÃûÁË
  SetMissionV(1, random(100000))
	local d= GetGlobalValue(405)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(405,0)
	end;

	local d= GetGlobalValue(406)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(406,0)
	end;

	local d= GetGlobalValue(407)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(407,0)
	end;

	local d= GetGlobalValue(408)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(408,0)
	end;

	local d= GetGlobalValue(409)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(409,0)
	end;  
  RevivalAllNpc();  
  AddGlobalCountNews("<color=green>Cöa V¹n Tiªn trËn ( thñy)<color> ®· më, mäi ng­êi cã thÓ ®Õn <color=green>Xi V­u Mé<color> dïng Thñy Linh phï ®Ó vµo.", 1);
end;

function RunMission()
    SetGlobalValue(2,2);--ÐÞ¸ÄÕ½¶·×´Ì¬
	idx = 0;
	for i = 1 , 500 do 
	 idx, pidx = GetNextPlayer(2,idx, 0);
	 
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
	Msg2MSAll(2, "TrËn chiÕn b¾t ®Çu, mäi ng­êi h·y anh dòng chiÕn ®Êu!");
	 
end;

function EndMission()
	local d= GetGlobalValue(428)--Çå³ý´«ËÍÃÅ
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(428,0)
	end;
  SetGlobalValue(2,0);--²»ÔÊÐí±¨ÃûÁË
  StopMissionTimer(2,3);
  GameOver();
  AddLocalCountNews("<color=green>Cöa V¹n Tiªn trËn ( thñy)<color> ®· ®ãng.", 1);
end;

function GameOver()
  idx = 0;
  for i = 1 , 100 do 
	  idx, pidx = GetNextPlayer(2,0,0);
	  if (idx == 0) then 
 	  	break;
 	  end;
	  	PlayerIndex = pidx;
		LockCamp(0)--½â³ýÕóÓªËø¶¨
		SetFightState(0)
		SetLogoutRV(0)
	  	NewWorld(4,1548,3232); -- ÍË³öµØÍ¼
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
