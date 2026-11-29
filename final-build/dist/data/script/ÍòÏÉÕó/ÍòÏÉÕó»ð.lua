--description: »ð
--author: yichuan
--date: 2005/3/10

function InitMission()
  StartMissionTimer(3,8,18*15*60);--15·ÖÖÓºó¹Ø±Õ,3misson,4timer±íÊ¾»ð
  SetGlobalValue(3,1);--ÔÊÐí±¨ÃûÁË
  SetMissionV(1, random(100000))
	local d= GetGlobalValue(410)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(410,0)
	end;

	local d= GetGlobalValue(411)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(411,0)
	end;

	local d= GetGlobalValue(412)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(412,0)
	end;

	local d= GetGlobalValue(413)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(413,0)
	end;

	local d= GetGlobalValue(414)--Çå³ý±¦Ïä
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(414,0)
	end;  
  RevivalAllNpc();  
  AddGlobalCountNews("<color=green>Cöa V¹n Tiªn trËn (Háa)<color> ®· më, mäi ng­êi cã thÓ ®Õn <color=green>Ngäc H­ Cung<color> dïng Háa Linh phï ®Ó vµo.", 1);
end;

function RunMission()
    SetGlobalValue(3,2);--ÐÞ¸ÄÕ½¶·×´Ì¬
	idx = 0;
	for i = 1 , 500 do 
	 idx, pidx = GetNextPlayer(3,idx, 0);
	 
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
	local d= GetGlobalValue(429)--Çå³ý´«ËÍÃÅ
	if (d > 0) then
		DelNpc(d)
		SetGlobalValue(429,0)
	end;
  SetGlobalValue(3,0);--²»ÔÊÐí±¨ÃûÁË
  StopMissionTimer(3,4);
  GameOver();
  AddLocalCountNews("<color=green>Cöa V¹n Tiªn trËn (Háa)<color> ®· ®ãng.", 1);
end;

function GameOver()
  idx = 0;
  for i = 1 , 100 do 
	  idx, pidx = GetNextPlayer(3,0,0);
	  if (idx == 0) then 
 	  	break;
 	  end;
	  	PlayerIndex = pidx;
		LockCamp(0)--½â³ýÕóÓªËø¶¨
		SetFightState(0)
		SetLogoutRV(0)
	  	NewWorld(3,1709,3105); -- ÍË³öµØÍ¼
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
